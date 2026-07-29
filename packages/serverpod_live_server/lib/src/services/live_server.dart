import 'dart:async';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'live_authorization.dart';
import 'live_channel_lock.dart';
import 'live_command_registry.dart';
import 'live_connection_registry.dart';
import 'live_event_store.dart';
import 'live_presence_config.dart';
import 'live_presence_registry.dart';
import 'live_retention.dart';
import 'live_snapshot.dart';

/// Configures durable local live delivery for a Serverpod application.
class LiveServer {
  LiveServer._({
    required LiveAuthorization authorize,
    required this.retention,
    required LivePresenceConfig presence,
  }) : _authorize = authorize,
       _presence = LivePresenceRegistry(presence);

  static LiveServer? _instance;

  /// Initializes the module before the host server starts.
  static LiveServer initialize(
    Serverpod pod, {
    required LiveAuthorization authorize,
    LiveRetention retention = const LiveRetention(maxEventsPerChannel: 1000),
    LivePresenceConfig presence = const LivePresenceConfig(),
  }) {
    final live = LiveServer._(
      authorize: authorize,
      retention: retention,
      presence: presence,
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
  }) {
    final live = LiveServer._(
      authorize: authorize,
      retention: retention,
      presence: presence,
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
  final LiveEventStore _store = LiveEventStore();
  final LiveChannelLock _channelLock = LiveChannelLock();
  final LiveConnectionRegistry _connections = LiveConnectionRegistry();
  final LivePresenceRegistry _presence;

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
      () => DatabaseUtil.runInTransactionOrSavepoint(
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
      ),
    );
    if (transaction == null) {
      fanOut(event);
    }
    return event;
  }

  /// Delivers an already committed durable [event] to local subscribers.
  void fanOut(LiveEvent event) => _connections.publish(event);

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
      fanOut(event);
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
    final subscriber = _presence.join(join, participantId);
    try {
      yield* subscriber.controller.stream;
    } finally {
      await _presence.remove(join.channel, subscriber);
    }
  }

  /// Refreshes a participant heartbeat and metadata.
  Future<void> heartbeatPresence(Session session, LivePresenceJoin join) async {
    if (!await _authorize(session, join.channel)) return;
    final participantId = _participantId(session, join);
    if (participantId != null) _presence.heartbeat(join, participantId);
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
      await _connections.remove(subscription.channel, subscriber);
    }
  }
}
