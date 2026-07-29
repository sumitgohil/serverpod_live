// Shared helpers for server unit tests.
//
// Keep this file dependency-light (no DB, no Serverpod boot). It exists so that
// every unit test reuses the same factories and avoids drifting definitions
// across files.
import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:serverpod_live_server/src/generated/protocol.dart';
import 'package:serverpod_live_server/src/services/live_authorization.dart';
import 'package:serverpod_live_server/src/services/live_connection_registry.dart';
import 'package:serverpod_live_server/src/services/live_presence_config.dart';
import 'package:serverpod_live_server/src/services/live_presence_registry.dart';

/// Builds a [LiveEvent] for tests. The [eventId] UUID embeds the cursor so the
/// value stays readable in assertion failures. Defaults mirror the existing
/// `LiveConnectionRegistry` test fixture so they can be used interchangeably.
LiveEvent makeEvent({
  int cursor = 1,
  String eventType = 'board.cards',
  String channel = 'board:demo',
  String payloadJson = '{}',
  DateTime? createdAt,
}) {
  return LiveEvent(
    eventId: UuidValue.fromString(
      '00000000-0000-7000-8000-${cursor.toString().padLeft(12, '0')}',
    ),
    channel: channel,
    cursor: cursor,
    eventType: eventType,
    payloadJson: payloadJson,
    createdAt: createdAt ?? DateTime.utc(2026),
  );
}

/// Convenience: a frame whose [LiveFrame.event] carries [event].
LiveFrame eventFrameOf(LiveEvent event) {
  return LiveFrame(kind: LiveFrameKind.event, event: event);
}

/// Convenience: a synchronized frame carrying [cursor].
LiveFrame synchronizedFrame(int cursor) {
  return LiveFrame(kind: LiveFrameKind.synchronized, cursor: cursor);
}

/// Adds a subscriber to the registry and returns it together with a collector
/// list that mirrors every frame pushed through the controller.
(List<LiveFrame>, LiveSubscriber) addSubscriberWithCollector(
  LiveConnectionRegistry registry,
  String channel,
) {
  final frames = <LiveFrame>[];
  final subscriber = registry.add(channel);
  final subscription = subscriber.controller.stream.listen(frames.add);
  // Eagerly tap future frames. The subscription is returned so callers can
  // cancel it during teardown.
  frames.add; // ignore: unused_local_variable
  subscription; // ignore: unused_local_variable
  return (frames, subscriber);
}

/// Builds a [LivePresenceJoin] for tests.
LivePresenceJoin makeJoin({
  String channel = 'demo',
  String participantId = 'p1',
  String displayName = 'Participant',
  String? metadataJson,
}) {
  return LivePresenceJoin(
    channel: channel,
    participantId: participantId,
    displayName: displayName,
    metadataJson: metadataJson,
  );
}

/// Joins [registry] with [join] and returns both the subscriber and a collector
/// of every frame pushed to its controller.
(List<LivePresenceFrame>, LivePresenceSubscriber) joinAndCollect(
  LivePresenceRegistry registry,
  LivePresenceJoin join,
  String id,
) {
  final frames = <LivePresenceFrame>[];
  final subscriber = registry.join(join, id);
  subscriber.controller.stream.listen(frames.add);
  return (frames, subscriber);
}

/// A presence config tuned for fast unit tests.
///
/// The heartbeat defaults to 1ms to avoid the busy-loop that
/// `Timer.periodic(Duration.zero, ...)` would create in real time. The
/// expiry defaults to 0 so prune fires on the very first tick.
LivePresenceConfig tinyPresence({
  Duration? hb,
  Duration? expiry,
}) {
  return LivePresenceConfig(
    heartbeatInterval: hb ?? const Duration(milliseconds: 1),
    expiry: expiry ?? Duration.zero,
  );
}

/// A reusable [LiveAuthorization] that always returns the supplied answer.
///
/// The signature matches [LiveAuthorization] exactly; the session parameter
/// is intentionally unused.
LiveAuthorization constantAuthorizer(bool answer) {
  // Wrap in a no-op cast because constructing a real Session requires
  // booting Serverpod. The wrapper is structurally a
  // `Future<bool> Function(Session, String)` so it satisfies the typedef
  // at compile time. The cast keeps the analyzer happy.
  return (dynamic session, String channel) async => answer;
}
