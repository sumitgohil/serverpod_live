import 'dart:async';

import 'package:serverpod_live_client/src/protocol/protocol.dart';

/// Local state for an ephemeral participant roster.
class LivePresence {
  /// Creates presence using generated module transport.
  LivePresence(
    Caller caller, {
    required this.join,
    this.heartbeatInterval = const Duration(seconds: 10),
  }) : _open = caller.live.joinPresence,
       _heartbeat = caller.live.heartbeatPresence;

  /// Creates presence from explicit transports, useful for tests and adapters.
  LivePresence.withTransport({
    required this.join,
    required Stream<LivePresenceFrame> Function(LivePresenceJoin join) open,
    required Future<void> Function(LivePresenceJoin join) heartbeat,
    this.heartbeatInterval = const Duration(seconds: 10),
  }) : _open = open,
       _heartbeat = heartbeat;

  final LivePresenceJoin join;
  final Duration heartbeatInterval;
  final Stream<LivePresenceFrame> Function(LivePresenceJoin join) _open;
  final Future<void> Function(LivePresenceJoin join) _heartbeat;
  final Map<String, LiveParticipant> _participants = {};
  final StreamController<List<LiveParticipant>> _changes =
      StreamController<List<LiveParticipant>>.broadcast();
  StreamSubscription<LivePresenceFrame>? _subscription;
  Timer? _timer;
  bool _disposed = false;

  /// Current participants ordered by display name.
  List<LiveParticipant> get participants => List.unmodifiable(_ordered());

  /// Emits an immutable roster for every server presence frame.
  Stream<List<LiveParticipant>> get changes => _changes.stream;

  /// Starts presence and periodic server heartbeats.
  void start() {
    if (_disposed) {
      throw StateError('A disposed LivePresence cannot be started.');
    }
    if (_subscription != null) return;
    _subscription = _open(join).listen(
      _apply,
      onDone: () {
        _subscription = null;
        _timer?.cancel();
        _timer = null;
      },
    );
    _timer = Timer.periodic(
      heartbeatInterval,
      (_) => unawaited(_heartbeat(join)),
    );
  }

  /// Stops the stream and heartbeats while preserving the local roster.
  Future<void> pause() async {
    _timer?.cancel();
    _timer = null;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
  }

  /// Reopens the presence stream and resumes heartbeats.
  void resume() => start();

  /// Stops heartbeat, stream subscription, and roster listeners.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await pause();
    await _changes.close();
  }

  void _apply(LivePresenceFrame frame) {
    switch (frame.kind) {
      case LivePresenceFrameKind.snapshot:
        _participants
          ..clear()
          ..addEntries(
            (frame.participants ?? []).map((item) => MapEntry(item.id, item)),
          );
      case LivePresenceFrameKind.entered:
      case LivePresenceFrameKind.updated:
        final participant = frame.participant;
        if (participant != null) _participants[participant.id] = participant;
      case LivePresenceFrameKind.left:
        final participant = frame.participant;
        if (participant != null) _participants.remove(participant.id);
      case LivePresenceFrameKind.authorizationDenied:
        return;
    }
    _changes.add(List.unmodifiable(_ordered()));
  }

  List<LiveParticipant> _ordered() {
    final items = _participants.values.toList()
      ..sort((left, right) => left.displayName.compareTo(right.displayName));
    return items;
  }
}
