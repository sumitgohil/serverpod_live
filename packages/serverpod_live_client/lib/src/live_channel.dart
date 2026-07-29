import 'dart:async';

import 'package:serverpod_live_client/src/protocol/protocol.dart';

import 'live_channel_status.dart';
import 'live_event_codec.dart';

/// Opens the generated Serverpod stream for one subscription request.
typedef LiveStreamOpener =
    Stream<LiveFrame> Function(
      LiveSubscription subscription,
    );

/// A decoded durable event and its channel cursor.
class LiveChannelEvent<T> {
  /// Creates an event delivered by [LiveChannel].
  const LiveChannelEvent({required this.cursor, required this.value});

  /// The contiguous cursor that was successfully applied.
  final int cursor;

  /// The decoded application value.
  final T value;
}

/// A typed, self-recovering subscription to a durable Serverpod channel.
class LiveChannel<T> {
  /// Creates a channel. Call [resume] to open its stream.
  LiveChannel({
    required this.name,
    required this.codec,
    required LiveStreamOpener open,
    Duration Function(int attempt)? retryDelay,
  }) : _open = open,
       _retryDelay = retryDelay ?? _defaultRetryDelay;

  /// Channel name, including the host application's namespace.
  final String name;

  /// Codec used to decode channel events.
  final LiveEventCodec<T> codec;

  final LiveStreamOpener _open;
  final Duration Function(int attempt) _retryDelay;
  final StreamController<LiveChannelEvent<T>> _events =
      StreamController<LiveChannelEvent<T>>.broadcast();
  final StreamController<LiveChannelStatus> _statuses =
      StreamController<LiveChannelStatus>.broadcast();

  StreamSubscription<LiveFrame>? _subscription;
  Timer? _retryTimer;
  int _connectionToken = 0;
  int _retryAttempt = 0;
  bool _paused = true;
  bool _disposed = false;
  bool _recovering = false;

  /// Typed events applied in cursor order.
  Stream<LiveChannelEvent<T>> get events => _events.stream;

  /// State changes for the current subscription lifecycle.
  Stream<LiveChannelStatus> get statuses => _statuses.stream;

  /// Current lifecycle state.
  LiveChannelStatus get status => _status;
  LiveChannelStatus _status = LiveChannelStatus.paused;

  /// Last contiguous cursor successfully applied by this channel.
  int get lastCursor => _lastCursor;
  int _lastCursor = 0;

  /// Number of replayed events applied while recovering.
  int get recoveredEventCount => _recoveredEventCount;
  int _recoveredEventCount = 0;

  /// Starts or resumes the subscription from [lastCursor].
  void resume() {
    _ensureUsable();
    if (!_paused) return;
    _paused = false;
    _connect(recovering: _recovering || _lastCursor > 0);
  }

  /// Stops the active stream without changing the saved cursor.
  Future<void> pause() {
    if (_disposed || _paused) return Future<void>.value();
    _paused = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    _connectionToken++;
    final subscription = _subscription;
    _subscription = null;
    _recovering = true;
    _setStatus(LiveChannelStatus.paused);
    unawaited(subscription?.cancel());
    return Future<void>.value();
  }

  /// Reopens after the host application has loaded a fresh snapshot at [cursor].
  Future<void> restartFrom(int cursor) async {
    if (cursor < 0) {
      throw ArgumentError.value(cursor, 'cursor', 'Must not be negative.');
    }
    _ensureUsable();
    await pause();
    _lastCursor = cursor;
    _recoveredEventCount = 0;
    resume();
  }

  /// Releases stream resources and closes the public streams.
  Future<void> dispose() async {
    if (_disposed) return;
    await pause();
    _disposed = true;
    await _events.close();
    await _statuses.close();
  }

  void _connect({required bool recovering}) {
    if (_paused || _disposed) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    _recovering = recovering;
    _setStatus(
      recovering ? LiveChannelStatus.recovering : LiveChannelStatus.connecting,
    );

    final token = ++_connectionToken;
    try {
      final stream = _open(
        LiveSubscription(channel: name, afterCursor: _lastCursor),
      );
      _subscription = stream.listen(
        (frame) => _onFrame(token, frame),
        onError: (Object error, StackTrace stackTrace) {
          _onStreamLoss(token, error);
        },
        onDone: () => _onStreamDone(token),
        cancelOnError: false,
      );
      _setStatus(LiveChannelStatus.connected);
    } catch (error) {
      _onStreamLoss(token, error);
    }
  }

  void _onFrame(int token, LiveFrame frame) {
    if (!_isCurrent(token)) return;
    switch (frame.kind) {
      case LiveFrameKind.event:
        final event = frame.event;
        if (event == null) {
          _fail('Received an event frame without an event payload.');
          return;
        }
        _applyEvent(token, event);
      case LiveFrameKind.synchronized:
        _retryAttempt = 0;
        _recovering = false;
        _setStatus(LiveChannelStatus.synchronized);
      case LiveFrameKind.resyncRequired:
        _setStatus(LiveChannelStatus.resyncRequired);
      case LiveFrameKind.authorizationDenied:
        _fail('The server denied access to channel "$name".');
    }
  }

  void _applyEvent(int token, LiveEvent event) {
    if (event.eventType != codec.eventType) {
      _fail(
        'Expected ${codec.eventType} but received ${event.eventType} on "$name".',
      );
      return;
    }
    if (event.cursor <= _lastCursor) return;
    if (event.cursor != _lastCursor + 1) {
      _restartForGap(token);
      return;
    }

    try {
      final value = codec.decode(event.payloadJson);
      _lastCursor = event.cursor;
      if (_recovering) _recoveredEventCount++;
      _events.add(LiveChannelEvent(cursor: event.cursor, value: value));
    } catch (error) {
      _fail('Failed to decode ${codec.eventType}: $error');
    }
  }

  void _restartForGap(int token) {
    if (!_isCurrent(token)) return;
    _recovering = true;
    _connectionToken++;
    final subscription = _subscription;
    _subscription = null;
    unawaited(subscription?.cancel());
    _scheduleReconnect();
  }

  void _onStreamLoss(int token, Object error) {
    if (!_isCurrent(token)) return;
    _subscription = null;
    _recovering = true;
    _scheduleReconnect();
  }

  void _onStreamDone(int token) {
    if (!_isCurrent(token) || _status == LiveChannelStatus.resyncRequired) {
      return;
    }
    _subscription = null;
    _recovering = true;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_paused || _disposed) return;
    _setStatus(LiveChannelStatus.recovering);
    final delay = _retryDelay(_retryAttempt++);
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => _connect(recovering: true));
  }

  void _fail(String message) {
    if (_disposed) return;
    _paused = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    final subscription = _subscription;
    _subscription = null;
    unawaited(subscription?.cancel());
    _setStatus(LiveChannelStatus.failed);
    _events.addError(StateError(message));
  }

  bool _isCurrent(int token) =>
      !_disposed && !_paused && token == _connectionToken;

  void _setStatus(LiveChannelStatus next) {
    if (_status == next || _disposed) return;
    _status = next;
    _statuses.add(next);
  }

  void _ensureUsable() {
    if (_disposed) {
      throw StateError('A disposed LiveChannel cannot be resumed.');
    }
  }

  static Duration _defaultRetryDelay(int attempt) {
    final multiplier = 1 << attempt.clamp(0, 5).toInt();
    return Duration(milliseconds: 250 * multiplier);
  }
}
