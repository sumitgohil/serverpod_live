import 'dart:async';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'live_authorization.dart';
import 'live_channel_lock.dart';
import 'live_command_registry.dart';
import 'live_connection_registry.dart';
import 'live_delivery_mode.dart';
import 'live_event_store.dart';
import 'live_message_publisher.dart';
import 'live_presence_config.dart';
import 'live_presence_registry.dart';
import 'live_redis_fanout_config.dart';
import 'live_retention.dart';
import 'live_snapshot.dart';

/// Configures durable local live delivery for a Serverpod application.
class LiveServer {
  LiveServer._({
    required LiveAuthorization authorize,
    required this.retention,
    required LivePresenceConfig presence,
    required this.deliveryMode,
    required LiveRedisFanoutConfig redisFanout,
    LiveMessagePublisher? messagePublisher,
    LiveFanoutErrorHandler? onFanoutError,
  }) : _authorize = authorize,
       _presence = LivePresenceRegistry(presence),
       _redisFanout = redisFanout,
       _messagePublisher = messagePublisher,
       _onFanoutError = onFanoutError ?? _reportUnhandledFanoutError;

  static LiveServer? _instance;

  /// Initializes the module before the host server starts.
  static LiveServer initialize(
    Serverpod pod, {
    required LiveAuthorization authorize,
    LiveRetention retention = const LiveRetention(maxEventsPerChannel: 1000),
    LivePresenceConfig presence = const LivePresenceConfig(),
    LiveDeliveryMode deliveryMode = LiveDeliveryMode.local,
    LiveRedisFanoutConfig redisFanout = const LiveRedisFanoutConfig(),
    LiveFanoutErrorHandler? onFanoutError,
  }) {
    final live = LiveServer._(
      authorize: authorize,
      retention: retention,
      presence: presence,
      deliveryMode: deliveryMode,
      redisFanout: redisFanout,
      messagePublisher: ServerpodLiveMessagePublisher(
        pod.server.messageCentral,
      ),
      onFanoutError: onFanoutError,
    );
    _instance = live;
    return live;
  }

  /// Initializes an isolated instance for database-backed module tests.
  ///
  /// Production hosts must use [initialize] during Serverpod startup.
  static LiveServer createForTesting({
    required LiveAuthorization authorize,
    LiveRetention retention = const LiveRetention(maxEventsPerChannel: 1000),
    LivePresenceConfig presence = const LivePresenceConfig(),
    LiveDeliveryMode deliveryMode = LiveDeliveryMode.local,
    LiveRedisFanoutConfig redisFanout = const LiveRedisFanoutConfig(),
    LiveMessagePublisher? messagePublisher,
    LiveFanoutErrorHandler? onFanoutError,
  }) {
    final live = LiveServer._(
      authorize: authorize,
      retention: retention,
      presence: presence,
      deliveryMode: deliveryMode,
      redisFanout: redisFanout,
      messagePublisher: messagePublisher,
      onFanoutError: onFanoutError,
    );
    _instance = live;
    return live;
  }

  /// Returns the configured server instance.
  static LiveServer get instance {
    final instance = _instance;
    if (instance == null) {
      throw StateError('LiveServer.initialize must be called before use.');
    }
    return instance;
  }

  final LiveAuthorization _authorize;
  final LiveRetention retention;

  /// The configured local or Redis-backed fan-out deployment mode.
  final LiveDeliveryMode deliveryMode;
  final LiveEventStore _store = LiveEventStore();
  final LiveChannelLock _channelLock = LiveChannelLock();
  final LiveConnectionRegistry _connections = LiveConnectionRegistry();
  final LivePresenceRegistry _presence;
  final LiveRedisFanoutConfig _redisFanout;
  final LiveMessagePublisher? _messagePublisher;
  final LiveFanoutErrorHandler _onFanoutError;
  final Map<String, Future<void>> _fanoutTails = {};

  /// Server-owned command handlers available to connected clients.
  final LiveCommandRegistry commands = LiveCommandRegistry();

  /// Persists [eventType] and [payloadJson] with [mutate].
  ///
  /// Passing [transaction] joins an outer transaction and deliberately defers
  /// fan-out; the owner must call [fanOut] after that transaction commits.
  Future<LiveEvent> publish(
    Session session, {
    required String channel,
    required String eventType,
    required String payloadJson,
    required Future<void> Function(Transaction transaction) mutate,
    Transaction? transaction,
  }) async {
    final event = await _channelLock.synchronized(
      channel,
      () => _appendWithRetry(
        session,
        channel: channel,
        eventType: eventType,
        payloadJson: payloadJson,
        mutate: mutate,
        transaction: transaction,
      ),
    );
    if (transaction == null) {
      await fanOut(event, session: session);
    }
    return event;
  }

  Future<LiveEvent> _appendWithRetry(
    Session session, {
    required String channel,
    required String eventType,
    required String payloadJson,
    required Future<void> Function(Transaction transaction) mutate,
    required Transaction? transaction,
  }) async {
    if (transaction != null) {
      return _appendOnce(
        session,
        channel: channel,
        eventType: eventType,
        payloadJson: payloadJson,
        mutate: mutate,
        transaction: transaction,
      );
    }

    for (var attempt = 0; ; attempt++) {
      try {
        return await _appendOnce(
          session,
          channel: channel,
          eventType: eventType,
          payloadJson: payloadJson,
          mutate: mutate,
          transaction: null,
        );
      } on DatabaseQueryException catch (error) {
        if (!_isRetryableContention(error) || attempt == 3) rethrow;
        await Future<void>.delayed(
          Duration(milliseconds: 5 * (1 << attempt)),
        );
      }
    }
  }

  Future<LiveEvent> _appendOnce(
    Session session, {
    required String channel,
    required String eventType,
    required String payloadJson,
    required Future<void> Function(Transaction transaction) mutate,
    required Transaction? transaction,
  }) {
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      transaction,
      (transaction) async {
        final event = await _store.append(
          session,
          channel: channel,
          eventType: eventType,
          payloadJson: payloadJson,
          transaction: transaction,
          retention: retention,
        );
        await mutate(transaction);
        return event;
      },
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.serializable,
      ),
    );
  }

  bool _isRetryableContention(DatabaseQueryException error) {
    return error.code == PgErrorCode.serializationFailure ||
        error.code == PgErrorCode.uniqueViolation;
  }

  /// Delivers an already committed durable [event] to connected subscribers.
  ///
  /// Redis delivery is queued after commit and does not delay the caller.
  ///
  /// The durable record remains the recovery source if Redis is unavailable or
  /// a subscriber misses a message. Redis work is serialized per channel,
  /// retried according to [LiveRedisFanoutConfig], and failures are sent to the
  /// configured [LiveFanoutErrorHandler]. A [session] is only required when no
  /// process-wide [LiveMessagePublisher] was supplied during initialization.
  Future<void> fanOut(LiveEvent event, {Session? session}) async {
    if (deliveryMode == LiveDeliveryMode.local) {
      _connections.publish(event);
      return;
    }
    final publisher =
        _messagePublisher ??
        (session == null
            ? null
            : ServerpodLiveMessagePublisher(session.server.messageCentral));
    if (publisher == null) {
      throw StateError('Redis fan-out requires the publishing Session.');
    }
    _queueRedisMessage(_eventTopic(event.channel), event, publisher);
  }

  /// Reads the current cursor for an application snapshot.
  Future<int> currentCursor(Session session, String channel) async {
    await _ensureAuthorized(session, channel);
    return _store.currentCursor(session, channel);
  }

  /// Reads an application snapshot and the cursor from which to subscribe.
  ///
  /// The channel is locked through the cursor read and [read] callback. A
  /// client resumes from the returned cursor, so a locally committed mutation
  /// is either in the snapshot or replayed afterwards, never skipped.
  Future<LiveSnapshot<T>> snapshot<T>(
    Session session, {
    required String channel,
    required Future<T> Function(Transaction transaction) read,
  }) async {
    await _ensureAuthorized(session, channel);
    return _channelLock.synchronized(
      channel,
      () => DatabaseUtil.runInTransactionOrSavepoint(
        session.db,
        null,
        (transaction) async {
          final cursor = await _store.captureHighWaterCursor(
            session,
            channel,
            transaction: transaction,
            ensureExists: true,
          );
          final value = await read(transaction);
          return LiveSnapshot(value: value, cursor: cursor);
        },
      ),
    );
  }

  /// Executes a registered idempotent client command.
  Future<LiveCommandReceipt> executeCommand(
    Session session,
    LiveCommandRequest request,
  ) async {
    final execution = await commands.execute(session, request);
    for (final event in execution.events) {
      await fanOut(event, session: session);
    }
    return execution.receipt;
  }

  /// Opens a local ephemeral presence stream.
  Stream<LivePresenceFrame> joinPresence(
    Session session,
    LivePresenceJoin join,
  ) async* {
    if (!await _authorize(session, join.channel)) {
      yield LivePresenceFrame(kind: LivePresenceFrameKind.authorizationDenied);
      return;
    }
    final participantId = _participantId(session, join);
    if (participantId == null) {
      yield LivePresenceFrame(
        kind: LivePresenceFrameKind.authorizationDenied,
        message: 'Anonymous presence requires a participant id.',
      );
      return;
    }
    void remotePresenceListener(SerializableModel message) {
      if (message is LivePresenceFrame) {
        _presence.applyRemote(join.channel, message);
      }
    }

    if (deliveryMode == LiveDeliveryMode.redis) {
      session.messages.addListener(
        _presenceTopic(join.channel),
        remotePresenceListener,
      );
    }

    final subscriber = _presence.join(join, participantId);
    try {
      if (deliveryMode == LiveDeliveryMode.redis) {
        _postPresence(
          session,
          join.channel,
          LivePresenceFrame(
            kind: LivePresenceFrameKind.updated,
            participant: _presence.participant(join.channel, participantId),
          ),
        );
      }
      yield* subscriber.controller.stream;
    } finally {
      await _presence.remove(join.channel, subscriber);
      if (deliveryMode == LiveDeliveryMode.redis) {
        session.messages.removeListener(
          _presenceTopic(join.channel),
          remotePresenceListener,
        );
      }
    }
  }

  /// Refreshes a participant heartbeat and metadata.
  Future<void> heartbeatPresence(Session session, LivePresenceJoin join) async {
    if (!await _authorize(session, join.channel)) return;
    final participantId = _participantId(session, join);
    if (participantId == null) return;
    _presence.heartbeat(join, participantId);
    if (deliveryMode == LiveDeliveryMode.redis) {
      _postPresence(
        session,
        join.channel,
        LivePresenceFrame(
          kind: LivePresenceFrameKind.updated,
          participant: _presence.participant(join.channel, participantId),
        ),
      );
    }
  }

  String? _participantId(Session session, LivePresenceJoin join) {
    final user = session.authenticated;
    if (user != null) return 'user:${user.userIdentifier}';
    final participantId = join.participantId;
    return participantId == null || participantId.isEmpty
        ? null
        : participantId;
  }

  Future<void> _ensureAuthorized(Session session, String channel) async {
    if (!await _authorize(session, channel)) {
      throw StateError('The server denied access to channel "$channel".');
    }
  }

  /// Opens a subscription that reauthorizes and replays from its cursor.
  Stream<LiveFrame> subscribe(
    Session session,
    LiveSubscription subscription,
  ) async* {
    if (!await _authorize(session, subscription.channel)) {
      yield LiveFrame(kind: LiveFrameKind.authorizationDenied);
      return;
    }

    final subscriber = _connections.add(subscription.channel);
    void remoteEventListener(SerializableModel message) {
      if (message is LiveEvent && message.channel == subscription.channel) {
        subscriber.addEvent(message);
      }
    }

    if (deliveryMode == LiveDeliveryMode.redis) {
      session.messages.addListener(
        _eventTopic(subscription.channel),
        remoteEventListener,
      );
    }
    try {
      try {
        await _channelLock.synchronized(subscription.channel, () async {
          final highWaterCursor = await _store.captureHighWaterCursor(
            session,
            subscription.channel,
          );
          final replay = await _store.replay(
            session,
            channel: subscription.channel,
            afterCursor: subscription.afterCursor,
            throughCursor: highWaterCursor,
          );
          subscriber.discardPendingThrough(highWaterCursor);
          for (final event in replay) {
            subscriber.addReplay(event);
          }
          subscriber.synchronized(highWaterCursor);
        });
      } on LiveResyncRequiredException {
        yield LiveFrame(
          kind: LiveFrameKind.resyncRequired,
          message: 'The requested cursor is older than retained history.',
        );
        return;
      }

      yield* subscriber.controller.stream;
    } finally {
      if (deliveryMode == LiveDeliveryMode.redis) {
        session.messages.removeListener(
          _eventTopic(subscription.channel),
          remoteEventListener,
        );
      }
      await _connections.remove(subscription.channel, subscriber);
    }
  }

  void _postPresence(
    Session session,
    String channel,
    LivePresenceFrame frame,
  ) {
    if (frame.participant == null) return;
    final topic = _presenceTopic(channel);
    final publisher =
        _messagePublisher ??
        ServerpodLiveMessagePublisher(session.server.messageCentral);
    _queueRedisMessage(topic, frame, publisher);
  }

  void _queueRedisMessage(
    String topic,
    SerializableModel message,
    LiveMessagePublisher publisher,
  ) {
    final previous = _fanoutTails[topic];
    final queued =
        (previous == null
                ? Future<void>.value()
                : previous.catchError((Object _, StackTrace _) {}))
            .then((_) => _postRedisMessage(topic, message, publisher));
    late final Future<void> tracked;
    tracked = queued.whenComplete(() {
      if (identical(_fanoutTails[topic], tracked)) {
        _fanoutTails.remove(topic);
      }
    });
    _fanoutTails[topic] = tracked;
    unawaited(
      tracked.catchError((Object error, StackTrace stackTrace) {
        _onFanoutError(error, stackTrace);
      }),
    );
  }

  Future<void> _postRedisMessage(
    String topic,
    SerializableModel message,
    LiveMessagePublisher publisher,
  ) async {
    Object? lastError;
    StackTrace? lastStackTrace;
    for (var attempt = 0; attempt < _redisFanout.maxAttempts; attempt++) {
      try {
        final posted = await publisher
            .post(topic, message)
            .timeout(_redisFanout.deliveryTimeout);
        if (posted) return;
        lastError = LiveRedisFanoutException(topic);
        lastStackTrace = StackTrace.current;
      } on Object catch (error, stackTrace) {
        lastError = error;
        lastStackTrace = stackTrace;
      }
      if (attempt + 1 < _redisFanout.maxAttempts) {
        await Future<void>.delayed(_redisFanout.retryDelay(attempt));
      }
    }
    Error.throwWithStackTrace(lastError!, lastStackTrace!);
  }

  static void _reportUnhandledFanoutError(
    Object error,
    StackTrace stackTrace,
  ) {
    Zone.current.handleUncaughtError(error, stackTrace);
  }

  static String _eventTopic(String channel) => 'serverpod_live.events:$channel';

  static String _presenceTopic(String channel) =>
      'serverpod_live.presence:$channel';
}

/// Indicates that Redis did not accept a cross-instance live update.
class LiveRedisFanoutException implements Exception {
  /// Creates an exception for the affected Redis [topic].
  const LiveRedisFanoutException(this.topic);

  /// The Serverpod MessageCentral topic that could not be published.
  final String topic;
}
