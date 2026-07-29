import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  group('Protocol enum mapping', () {
    test('LiveFrameKind.fromJson maps every value', () {
      expect(LiveFrameKind.fromJson('event'), LiveFrameKind.event);
      expect(
        LiveFrameKind.fromJson('synchronized'),
        LiveFrameKind.synchronized,
      );
      expect(
        LiveFrameKind.fromJson('resyncRequired'),
        LiveFrameKind.resyncRequired,
      );
      expect(
        LiveFrameKind.fromJson('authorizationDenied'),
        LiveFrameKind.authorizationDenied,
      );
    });

    test('LiveFrameKind.fromJson throws ArgumentError on unknown value', () {
      expect(
        () => LiveFrameKind.fromJson('not-a-frame-kind'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('LivePresenceFrameKind.fromJson maps every value', () {
      expect(
        LivePresenceFrameKind.fromJson('snapshot'),
        LivePresenceFrameKind.snapshot,
      );
      expect(
        LivePresenceFrameKind.fromJson('entered'),
        LivePresenceFrameKind.entered,
      );
      expect(
        LivePresenceFrameKind.fromJson('updated'),
        LivePresenceFrameKind.updated,
      );
      expect(
        LivePresenceFrameKind.fromJson('left'),
        LivePresenceFrameKind.left,
      );
      expect(
        LivePresenceFrameKind.fromJson('authorizationDenied'),
        LivePresenceFrameKind.authorizationDenied,
      );
    });

    test('LivePresenceFrameKind.fromJson throws ArgumentError on unknown', () {
      expect(
        () => LivePresenceFrameKind.fromJson('not-a-presence-kind'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('Generated model round-trips', () {
    test('LiveEvent round-trips', () {
      final original = LiveEvent(
        eventId: UuidValue.fromString(
          '00000000-0000-7000-8000-000000000001',
        ),
        channel: 'demo',
        cursor: 1,
        eventType: 'demo.event',
        payloadJson: '{"x":1}',
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final restored = LiveEvent.fromJson(original.toJson());
      expect(restored.eventId, original.eventId);
      expect(restored.channel, original.channel);
      expect(restored.cursor, original.cursor);
      expect(restored.eventType, original.eventType);
      expect(restored.payloadJson, original.payloadJson);
      expect(restored.createdAt.toUtc(), original.createdAt.toUtc());
    });

    test('LiveFrame round-trips with nested event', () {
      final event = LiveEvent(
        eventId: UuidValue.fromString(
          '00000000-0000-7000-8000-000000000002',
        ),
        channel: 'demo',
        cursor: 1,
        eventType: 'demo.event',
        payloadJson: '{}',
        createdAt: DateTime.utc(2026),
      );
      final original = LiveFrame(
        kind: LiveFrameKind.event,
        event: event,
        cursor: null,
        message: 'note',
      );
      final restored = LiveFrame.fromJson(original.toJson());
      expect(restored.kind, original.kind);
      expect(restored.event?.cursor, 1);
      expect(restored.message, 'note');
    });

    test('LiveSubscription round-trips', () {
      final original = LiveSubscription(channel: 'demo', afterCursor: 5);
      final restored = LiveSubscription.fromJson(original.toJson());
      expect(restored.channel, 'demo');
      expect(restored.afterCursor, 5);
    });

    test(
      'LiveCommandRequest round-trips with and without anonymousParticipantId',
      () {
        final withAnon = LiveCommandRequest(
          commandId: UuidValue.fromString(
            '00000000-0000-7000-8000-000000000003',
          ),
          commandType: 'demo.command',
          channel: 'demo',
          payloadJson: '{}',
          anonymousParticipantId: 'anonymous-x',
        );
        final restoredWith = LiveCommandRequest.fromJson(withAnon.toJson());
        expect(restoredWith.anonymousParticipantId, 'anonymous-x');

        final withoutAnon = LiveCommandRequest(
          commandId: UuidValue.fromString(
            '00000000-0000-7000-8000-000000000004',
          ),
          commandType: 'demo.command',
          channel: 'demo',
          payloadJson: '{}',
        );
        final restoredWithout = LiveCommandRequest.fromJson(
          withoutAnon.toJson(),
        );
        expect(restoredWithout.anonymousParticipantId, isNull);
      },
    );

    test('LiveCommandReceipt round-trips with and without optional fields', () {
      final withAll = LiveCommandReceipt(
        commandId: UuidValue.fromString(
          '00000000-0000-7000-8000-000000000005',
        ),
        accepted: true,
        message: 'ok',
        eventCursor: 9,
      );
      final restored = LiveCommandReceipt.fromJson(withAll.toJson());
      expect(restored.message, 'ok');
      expect(restored.eventCursor, 9);

      final minimal = LiveCommandReceipt(
        commandId: UuidValue.fromString(
          '00000000-0000-7000-8000-000000000006',
        ),
        accepted: false,
      );
      final restoredMinimal = LiveCommandReceipt.fromJson(minimal.toJson());
      expect(restoredMinimal.message, isNull);
      expect(restoredMinimal.eventCursor, isNull);
    });

    test('LiveParticipant round-trips with and without metadataJson', () {
      final withMeta = LiveParticipant(
        id: 'p1',
        displayName: 'Alice',
        metadataJson: '{"role":"admin"}',
        expiresAt: DateTime.utc(2026),
      );
      final restored = LiveParticipant.fromJson(withMeta.toJson());
      expect(restored.metadataJson, '{"role":"admin"}');

      final withoutMeta = LiveParticipant(
        id: 'p2',
        displayName: 'Bob',
        expiresAt: DateTime.utc(2026),
      );
      final restoredWithout = LiveParticipant.fromJson(withoutMeta.toJson());
      expect(restoredWithout.metadataJson, isNull);
    });

    test('LivePresenceJoin round-trips with and without participantId and '
        'metadataJson', () {
      final full = LivePresenceJoin(
        channel: 'demo',
        participantId: 'p1',
        displayName: 'Alice',
        metadataJson: '{"k":"v"}',
      );
      final restored = LivePresenceJoin.fromJson(full.toJson());
      expect(restored.participantId, 'p1');
      expect(restored.metadataJson, '{"k":"v"}');

      final minimal = LivePresenceJoin(
        channel: 'demo',
        displayName: 'Alice',
      );
      final restoredMinimal = LivePresenceJoin.fromJson(minimal.toJson());
      expect(restoredMinimal.participantId, isNull);
      expect(restoredMinimal.metadataJson, isNull);
    });

    test('LivePresenceFrame round-trips across all frame kinds', () {
      final snapshot = LivePresenceFrame(
        kind: LivePresenceFrameKind.snapshot,
        participants: [
          LiveParticipant(
            id: 'a',
            displayName: 'Alpha',
            expiresAt: DateTime.utc(2026),
          ),
        ],
      );
      final restoredSnapshot = LivePresenceFrame.fromJson(snapshot.toJson());
      expect(restoredSnapshot.participants?.length, 1);
      expect(restoredSnapshot.participants?.first.id, 'a');

      final entered = LivePresenceFrame(
        kind: LivePresenceFrameKind.entered,
        participant: LiveParticipant(
          id: 'b',
          displayName: 'Bravo',
          expiresAt: DateTime.utc(2026),
        ),
      );
      final restoredEntered = LivePresenceFrame.fromJson(entered.toJson());
      expect(restoredEntered.participant?.id, 'b');

      final denied = LivePresenceFrame(
        kind: LivePresenceFrameKind.authorizationDenied,
        message: 'forbidden',
      );
      final restoredDenied = LivePresenceFrame.fromJson(denied.toJson());
      expect(restoredDenied.kind, LivePresenceFrameKind.authorizationDenied);
      expect(restoredDenied.message, 'forbidden');
    });
  });

  group('copyWith sentinel behavior', () {
    test('LiveFrame.copyWith preserves untouched fields', () {
      final original = LiveFrame(
        kind: LiveFrameKind.event,
        event: LiveEvent(
          eventId: UuidValue.fromString(
            '00000000-0000-7000-8000-000000000007',
          ),
          channel: 'demo',
          cursor: 1,
          eventType: 'demo',
          payloadJson: '{}',
          createdAt: DateTime.utc(2026),
        ),
      );
      final updated = original.copyWith(kind: LiveFrameKind.synchronized);
      expect(updated.kind, LiveFrameKind.synchronized);
      // event is preserved by sentinel default.
      expect(updated.event?.cursor, 1);
    });

    test('LivePresenceFrame.copyWith preserves untouched fields', () {
      final original = LivePresenceFrame(
        kind: LivePresenceFrameKind.snapshot,
        participants: [
          LiveParticipant(
            id: 'a',
            displayName: 'Alpha',
            expiresAt: DateTime.utc(2026),
          ),
        ],
      );
      final updated = original.copyWith(message: 'hi');
      expect(updated.message, 'hi');
      expect(updated.participants?.length, 1);
    });
  });

  group('Protocol singleton', () {
    test('getClassNameFromObjectJson strips the serverpod_live. prefix', () {
      expect(
        Protocol.getClassNameFromObjectJson(
          {'__className__': 'serverpod_live.LiveEvent'},
        ),
        'LiveEvent',
      );
    });

    test('getClassNameFromObjectJson passes through non-serverpod_live '
        'prefixes', () {
      expect(
        Protocol.getClassNameFromObjectJson(
          {'__className__': 'other.LiveEvent'},
        ),
        'other.LiveEvent',
      );
    });

    test('getClassNameFromObjectJson returns null for non-Map input', () {
      expect(Protocol.getClassNameFromObjectJson(null), isNull);
      expect(Protocol.getClassNameFromObjectJson('string'), isNull);
      expect(Protocol.getClassNameFromObjectJson(42), isNull);
    });

    test('getClassNameForType returns the short name for each type', () {
      expect(Protocol.getClassNameForType(LiveEvent), 'LiveEvent');
      expect(Protocol.getClassNameForType(LiveFrame), 'LiveFrame');
      expect(Protocol.getClassNameForType(LiveFrameKind), 'LiveFrameKind');
      expect(
        Protocol.getClassNameForType(LivePresenceFrame),
        'LivePresenceFrame',
      );
      expect(
        Protocol.getClassNameForType(LivePresenceJoin),
        'LivePresenceJoin',
      );
      expect(Protocol.getClassNameForType(LiveParticipant), 'LiveParticipant');
      expect(
        Protocol.getClassNameForType(LiveSubscription),
        'LiveSubscription',
      );
    });

    test('getClassNameForType returns null for unknown type', () {
      expect(
        Protocol.getClassNameForType(String),
        isNull,
      );
    });

    test('mapRecordToJson returns null for null and throws for any record', () {
      expect(Protocol().mapRecordToJson(null), isNull);
      expect(
        () => Protocol().mapRecordToJson((name: 'x')),
        throwsA(isA<Exception>()),
      );
    });
  });
}
