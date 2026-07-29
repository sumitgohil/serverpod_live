// Shared helpers for server integration tests.
//
// Every integration test calls withServerpod(...). This file centralizes the
// tiny factories (seedCursor, publishOne, etc.) so test bodies stay focused on
// assertions.
//
// IMPORTANT: tests that need cross-transaction contention should pass
// `rollbackDatabase: RollbackDatabase.disabled` to withServerpod; helpers here
// continue to work because they open their own sessions.
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_test/serverpod_test.dart' show TestSessionBuilder;

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

/// Reads the committed cursor for [channel] via [LiveServer.currentCursor].
Future<int> currentCursorFor(
  TestSessionBuilder sessionBuilder,
  String channel,
) async {
  final session = sessionBuilder.build();
  try {
    final cursor = await LiveChannelCursor.db.findFirstRow(
      session,
      where: (t) => t.channel.equals(channel),
    );
    return cursor?.cursor ?? 0;
  } finally {
    await session.close();
  }
}

/// Publishes one durable event on [channel] with no application mutation.
Future<LiveEvent> publishOne(
  TestSessionBuilder sessionBuilder,
  String channel, {
  String eventType = 'test.event',
  String payloadJson = '{}',
}) async {
  final session = sessionBuilder.build();
  try {
    return await LiveServer.instance.publish(
      session,
      channel: channel,
      eventType: eventType,
      payloadJson: payloadJson,
      mutate: (_) async {},
    );
  } finally {
    await session.close();
  }
}

/// Builds a default [LiveSubscription] for tests.
LiveSubscription makeSubscription({
  String channel = 'demo',
  int afterCursor = 0,
}) => LiveSubscription(channel: channel, afterCursor: afterCursor);

/// Builds a default [LiveCommandRequest] for tests. A fresh commandId is
/// generated each call.
LiveCommandRequest makeCommandRequest({
  required String commandType,
  String channel = 'demo',
  String payloadJson = '{}',
  String? anonymousParticipantId = 'integration-client',
}) {
  return LiveCommandRequest(
    commandId: UuidValue.fromString(Uuid().v7()),
    commandType: commandType,
    channel: channel,
    payloadJson: payloadJson,
    anonymousParticipantId: anonymousParticipantId,
  );
}

/// Builds a default [LivePresenceJoin] for tests.
LivePresenceJoin makePresenceJoin({
  String channel = 'demo',
  String participantId = 'p1',
  String displayName = 'Participant',
  String? metadataJson,
}) => LivePresenceJoin(
  channel: channel,
  participantId: participantId,
  displayName: displayName,
  metadataJson: metadataJson,
);
