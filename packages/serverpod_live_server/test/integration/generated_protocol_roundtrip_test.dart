// Integration tests for generated model serialization round-trips.
//
// Requires docker postgres on localhost:9090.
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given the generated protocol',
    (sessionBuilder, _) {
      test('LiveChannelCursor round-trips through toJson/fromJson', () async {
        final session = sessionBuilder.build();
        try {
          final original = await LiveChannelCursor.db.insertRow(
            session,
            LiveChannelCursor(channel: 'demo:roundtrip', cursor: 5),
          );
          final restored = LiveChannelCursor.fromJson(original.toJson());
          expect(restored.channel, original.channel);
          expect(restored.cursor, original.cursor);
          expect(restored.id, original.id);
        } finally {
          await session.close();
        }
      });

      test('LiveDurableEvent round-trips through toJson/fromJson', () async {
        final session = sessionBuilder.build();
        try {
          final original = await LiveDurableEvent.db.insertRow(
            session,
            LiveDurableEvent(
              channel: 'demo:roundtrip-event',
              cursor: 1,
              eventType: 'demo.event',
              payloadJson: '{"x":1}',
              createdAt: DateTime.utc(2026, 1, 1),
            ),
          );
          final restored = LiveDurableEvent.fromJson(original.toJson());
          expect(restored.channel, original.channel);
          expect(restored.cursor, original.cursor);
          expect(restored.eventType, original.eventType);
          expect(restored.payloadJson, original.payloadJson);
          expect(restored.createdAt.toUtc(), original.createdAt.toUtc());
        } finally {
          await session.close();
        }
      });

      test(
        'LiveCommandReceiptRecord round-trips through toJson/fromJson',
        () async {
          final session = sessionBuilder.build();
          try {
            final id = UuidValue.fromString(Uuid().v7());
            final original = await LiveCommandReceiptRecord.db.insertRow(
              session,
              LiveCommandReceiptRecord(
                actorKey: 'anonymous:tester',
                commandId: id,
                accepted: true,
                message: 'ok',
                eventCursor: 42,
              ),
            );
            final restored = LiveCommandReceiptRecord.fromJson(
              original.toJson(),
            );
            expect(restored.actorKey, original.actorKey);
            expect(restored.commandId, original.commandId);
            expect(restored.accepted, original.accepted);
            expect(restored.message, original.message);
            expect(restored.eventCursor, original.eventCursor);
          } finally {
            await session.close();
          }
        },
      );
    },
    rollbackDatabase: RollbackDatabase.afterEach,
  );
}
