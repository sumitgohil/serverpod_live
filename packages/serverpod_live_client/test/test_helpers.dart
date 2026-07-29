// Shared helpers for client unit tests.
//
// Centralizes the FakeStreamOpener / FakeCommandSender / frame builders so the
// per-class test files stay focused on assertions.
import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart';

/// Captures every [LiveSubscription] request and exposes a broadcast
/// [StreamController] that tests use to push frames.
class FakeStreamOpener {
  FakeStreamOpener();

  final List<LiveSubscription> requests = [];
  final StreamController<LiveFrame> controller =
      StreamController<LiveFrame>.broadcast();

  Stream<LiveFrame> open(LiveSubscription subscription) {
    requests.add(subscription);
    return controller.stream;
  }
}

/// Captures every [LiveCommandRequest] sent and returns the receipt returned
/// by [nextReceipt] (defaulting to an accepted receipt).
class FakeCommandSender {
  FakeCommandSender({
    this.nextReceipt,
  });

  final List<LiveCommandRequest> requests = [];
  LiveCommandReceipt Function(LiveCommandRequest request)? nextReceipt;

  Future<LiveCommandReceipt> send(LiveCommandRequest request) async {
    requests.add(request);
    final receipt =
        nextReceipt?.call(request) ??
        LiveCommandReceipt(
          commandId: request.commandId,
          accepted: true,
        );
    return receipt;
  }
}

/// Builds an event frame carrying a [LiveEvent] at [cursor].
LiveFrame eventFrame(
  int cursor, {
  String channel = 'board:demo',
  String eventType = 'cardMoved',
  String? payloadJson,
  String? idSuffix,
}) {
  return LiveFrame(
    kind: LiveFrameKind.event,
    event: LiveEvent(
      eventId: UuidValue.fromString(
        '00000000-0000-7000-8000-${cursor.toString().padLeft(12, '0')}',
      ),
      channel: channel,
      cursor: cursor,
      eventType: eventType,
      payloadJson: payloadJson ?? '{"position":$cursor}',
      createdAt: DateTime.utc(2026),
    ),
  );
}

/// Builds a synchronized frame carrying [cursor].
LiveFrame syncedFrame(int cursor) =>
    LiveFrame(kind: LiveFrameKind.synchronized, cursor: cursor);

/// Builds a resync frame with the given [message].
LiveFrame resyncFrame([String message = 'reason']) =>
    LiveFrame(kind: LiveFrameKind.resyncRequired, message: message);

/// Builds an authorization-denied frame.
LiveFrame deniedFrame() => LiveFrame(kind: LiveFrameKind.authorizationDenied);

/// Builds a presence snapshot frame.
LivePresenceFrame snapshotFrame(List<LiveParticipant> participants) =>
    LivePresenceFrame(
      kind: LivePresenceFrameKind.snapshot,
      participants: participants,
    );

/// Builds a presence entered frame for one [participant].
LivePresenceFrame enteredFrame(LiveParticipant participant) =>
    LivePresenceFrame(
      kind: LivePresenceFrameKind.entered,
      participant: participant,
    );

/// Builds a presence updated frame for one [participant].
LivePresenceFrame updatedFrame(LiveParticipant participant) =>
    LivePresenceFrame(
      kind: LivePresenceFrameKind.updated,
      participant: participant,
    );

/// Builds a presence left frame for one [participant].
LivePresenceFrame leftFrame(LiveParticipant participant) => LivePresenceFrame(
  kind: LivePresenceFrameKind.left,
  participant: participant,
);

/// Builds a [LiveParticipant] for tests.
LiveParticipant makeParticipant({
  String id = 'p1',
  String name = 'Participant',
  Duration expiresIn = const Duration(seconds: 30),
  String? metadataJson,
}) => LiveParticipant(
  id: id,
  displayName: name,
  metadataJson: metadataJson,
  expiresAt: DateTime.utc(2026).add(expiresIn),
);

/// Builds a [LivePresenceJoin] for tests.
LivePresenceJoin makeJoin({
  String channel = 'demo',
  String? participantId = 'p1',
  String name = 'Participant',
  String? metadataJson,
}) => LivePresenceJoin(
  channel: channel,
  participantId: participantId,
  displayName: name,
  metadataJson: metadataJson,
);
