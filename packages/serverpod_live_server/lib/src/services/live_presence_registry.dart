import 'dart:async';

import '../generated/protocol.dart';
import 'live_presence_config.dart';

/// Maintains local ephemeral participant rosters and stream subscribers.
class LivePresenceRegistry {
  /// Creates a local registry and starts expiry pruning.
  LivePresenceRegistry(this._config) {
    _pruneTimer = Timer.periodic(_config.heartbeatInterval, (_) => _prune());
  }

  final LivePresenceConfig _config;
  late final Timer _pruneTimer;
  final Map<String, Map<String, _PresenceEntry>> _entries = {};
  final Map<String, Set<LivePresenceSubscriber>> _subscribers = {};
  final Map<String, Map<String, LiveParticipant>> _pendingRemoteUpdates = {};
  final Map<String, Timer> _remoteUpdateTimers = {};
  var _disposed = false;

  /// Adds or refreshes a participant and returns its stream subscriber.
  LivePresenceSubscriber join(LivePresenceJoin join, String participantId) {
    if (_disposed) {
      throw StateError('A disposed LivePresenceRegistry cannot accept joins.');
    }
    final now = DateTime.now().toUtc();
    final channelEntries = _entries.putIfAbsent(join.channel, () => {});
    final previous = channelEntries[participantId];
    final participant = LiveParticipant(
      id: participantId,
      displayName: join.displayName,
      metadataJson: join.metadataJson,
      expiresAt: now.add(_config.expiry),
    );
    final entry = previous ?? _PresenceEntry(participant);
    entry.participant = participant;
    channelEntries[participantId] = entry;
    final subscriber = LivePresenceSubscriber(participantId);
    entry.subscribers.add(subscriber);
    _subscribers.putIfAbsent(join.channel, () => {}).add(subscriber);
    subscriber.controller.add(
      LivePresenceFrame(
        kind: LivePresenceFrameKind.snapshot,
        participants: _participants(join.channel),
      ),
    );
    _broadcast(
      join.channel,
      LivePresenceFrame(
        kind: previous == null
            ? LivePresenceFrameKind.entered
            : LivePresenceFrameKind.updated,
        participant: participant,
      ),
      except: subscriber,
    );
    return subscriber;
  }

  /// Refreshes an existing participant heartbeat and optional metadata.
  void heartbeat(LivePresenceJoin join, String participantId) {
    final entry = _entries[join.channel]?[participantId];
    if (entry == null) return;
    final participant = LiveParticipant(
      id: participantId,
      displayName: join.displayName,
      metadataJson: join.metadataJson,
      expiresAt: DateTime.now().toUtc().add(_config.expiry),
    );
    entry.participant = participant;
    _broadcast(
      join.channel,
      LivePresenceFrame(
        kind: LivePresenceFrameKind.updated,
        participant: participant,
      ),
    );
  }

  /// Returns the participant currently represented by [participantId].
  LiveParticipant? participant(String channel, String participantId) {
    return _entries[channel]?[participantId]?.participant;
  }

  /// Applies an ephemeral update received from another Serverpod process.
  ///
  /// Remote presence is intentionally soft state. A missed Redis update is
  /// repaired by the sender's next heartbeat and ultimately expires at the
  /// [LiveParticipant.expiresAt] timestamp.
  void applyRemote(String channel, LivePresenceFrame frame) {
    final participant = frame.participant;
    if (participant == null) return;
    switch (frame.kind) {
      case LivePresenceFrameKind.entered:
      case LivePresenceFrameKind.updated:
        final entries = _entries.putIfAbsent(channel, () => {});
        final previous = entries[participant.id];
        final entry = previous ?? _PresenceEntry(participant);
        entry.participant = participant;
        entries[participant.id] = entry;
        if (previous == null) {
          _broadcast(
            channel,
            LivePresenceFrame(
              kind: LivePresenceFrameKind.entered,
              participant: participant,
            ),
          );
        } else {
          _queueRemoteUpdate(channel, participant);
        }
      case LivePresenceFrameKind.left:
        _discardPendingRemoteUpdate(channel, participant.id);
        final entry = _entries[channel]?.remove(participant.id);
        if (entry != null) {
          _broadcast(
            channel,
            LivePresenceFrame(
              kind: LivePresenceFrameKind.left,
              participant: entry.participant,
            ),
          );
        }
      case LivePresenceFrameKind.snapshot:
      case LivePresenceFrameKind.authorizationDenied:
        return;
    }
  }

  /// Removes a stream subscriber and emits left when its final connection ends.
  Future<void> remove(String channel, LivePresenceSubscriber subscriber) {
    _subscribers[channel]?.remove(subscriber);
    if (_subscribers[channel]?.isEmpty ?? false) _subscribers.remove(channel);
    final entry = _entries[channel]?[subscriber.participantId];
    entry?.subscribers.remove(subscriber);
    if (entry != null && entry.subscribers.isEmpty) {
      _entries[channel]?.remove(subscriber.participantId);
      _broadcast(
        channel,
        LivePresenceFrame(
          kind: LivePresenceFrameKind.left,
          participant: entry.participant,
        ),
      );
    }
    if (!subscriber.controller.isClosed) {
      // Closing from the surrounding stream generator's cancellation path must
      // not wait for that same cancellation to complete.
      unawaited(subscriber.controller.close());
    }
    return Future<void>.value();
  }

  /// Stops pruning and closes every open presence stream.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _pruneTimer.cancel();
    final subscribers = _subscribers.values
        .expand((entries) => entries)
        .toList(growable: false);
    _subscribers.clear();
    _entries.clear();
    for (final timer in _remoteUpdateTimers.values) {
      timer.cancel();
    }
    _remoteUpdateTimers.clear();
    _pendingRemoteUpdates.clear();
    for (final subscriber in subscribers) {
      if (!subscriber.controller.isClosed) {
        unawaited(subscriber.controller.close());
      }
    }
  }

  List<LiveParticipant> _participants(String channel) =>
      (_entries[channel]?.values ?? const <_PresenceEntry>[])
          .map((entry) => entry.participant)
          .toList(growable: false);

  void _broadcast(
    String channel,
    LivePresenceFrame frame, {
    LivePresenceSubscriber? except,
  }) {
    for (final subscriber in List<LivePresenceSubscriber>.from(
      _subscribers[channel] ?? const {},
    )) {
      if (!identical(subscriber, except) && !subscriber.controller.isClosed) {
        subscriber.controller.add(frame);
      }
    }
  }

  void _queueRemoteUpdate(String channel, LiveParticipant participant) {
    _pendingRemoteUpdates.putIfAbsent(channel, () => {})[participant.id] =
        participant;
    if (_remoteUpdateTimers.containsKey(channel)) return;
    _remoteUpdateTimers[channel] = Timer(
      _config.remoteUpdateCoalesceWindow,
      () => _flushRemoteUpdates(channel),
    );
  }

  void _flushRemoteUpdates(String channel) {
    _remoteUpdateTimers.remove(channel);
    final pending = _pendingRemoteUpdates.remove(channel);
    if (pending == null) return;
    for (final participant in pending.values) {
      if (!identical(
        _entries[channel]?[participant.id]?.participant,
        participant,
      )) {
        continue;
      }
      _broadcast(
        channel,
        LivePresenceFrame(
          kind: LivePresenceFrameKind.updated,
          participant: participant,
        ),
      );
    }
  }

  void _discardPendingRemoteUpdate(String channel, String participantId) {
    final pending = _pendingRemoteUpdates[channel];
    if (pending == null) return;
    pending.remove(participantId);
    if (pending.isNotEmpty) return;
    _pendingRemoteUpdates.remove(channel);
    _remoteUpdateTimers.remove(channel)?.cancel();
  }

  void _prune() {
    final now = DateTime.now().toUtc();
    for (final channel in List<String>.from(_entries.keys)) {
      final entries = _entries[channel]!;
      for (final entry in List<_PresenceEntry>.from(entries.values)) {
        if (!entry.participant.expiresAt.isAfter(now)) {
          entries.remove(entry.participant.id);
          _discardPendingRemoteUpdate(channel, entry.participant.id);
          _broadcast(
            channel,
            LivePresenceFrame(
              kind: LivePresenceFrameKind.left,
              participant: entry.participant,
            ),
          );
          for (final subscriber in List<LivePresenceSubscriber>.from(
            entry.subscribers,
          )) {
            _subscribers[channel]?.remove(subscriber);
            if (!subscriber.controller.isClosed) {
              unawaited(subscriber.controller.close());
            }
          }
          entry.subscribers.clear();
        }
      }
      if (entries.isEmpty) _entries.remove(channel);
      if (_subscribers[channel]?.isEmpty ?? false) {
        _subscribers.remove(channel);
      }
    }
  }
}

class _PresenceEntry {
  _PresenceEntry(this.participant);
  LiveParticipant participant;
  final Set<LivePresenceSubscriber> subscribers = {};
}

class LivePresenceSubscriber {
  LivePresenceSubscriber(this.participantId);
  final String participantId;
  final StreamController<LivePresenceFrame> controller = StreamController(
    sync: true,
  );
}
