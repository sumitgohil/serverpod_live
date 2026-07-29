import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';

void main() {
  group('LiveClient command dispatch', () {
    const codec = LiveCommandCodec<String>(
      commandType: 'board.addCard',
      encode: _encode,
    );

    test(
      'sends explicit command metadata and returns an accepted receipt',
      () async {
        late LiveCommandRequest request;
        final client = LiveClient.withOpener(
          (_) => const Stream.empty(),
          command: (value) async {
            request = value;
            return LiveCommandReceipt(
              commandId: value.commandId,
              accepted: true,
            );
          },
        );

        final receipt = await client.command(
          channel: 'board:demo',
          codec: codec,
          command: 'First card',
          anonymousParticipantId: 'client-a',
        );

        expect(receipt.accepted, isTrue);
        expect(request.commandType, 'board.addCard');
        expect(request.payloadJson, '{"title":"First card"}');
        expect(request.anonymousParticipantId, 'client-a');
      },
    );

    test('surfaces rejected command receipts as failures', () async {
      final client = LiveClient.withOpener(
        (_) => const Stream.empty(),
        command: (value) async => LiveCommandReceipt(
          commandId: value.commandId,
          accepted: false,
          message: 'Command access denied.',
        ),
      );

      expect(
        () => client.command(
          channel: 'board:demo',
          codec: codec,
          command: 'Blocked',
          anonymousParticipantId: 'client-a',
        ),
        throwsA(isA<LiveCommandFailure>()),
      );
    });

    test('command generates a v7 UUID when no commandId is provided', () async {
      final sender = FakeCommandSender();
      final client = LiveClient.withOpener(
        (_) => const Stream.empty(),
        command: sender.send,
      );
      await client.command(
        channel: 'demo',
        codec: codec,
        command: 'first',
        anonymousParticipantId: 'a',
      );
      await client.command(
        channel: 'demo',
        codec: codec,
        command: 'second',
        anonymousParticipantId: 'a',
      );
      expect(sender.requests, hasLength(2));
      expect(sender.requests[0].commandId, isNot(sender.requests[1].commandId));
    });

    test('command respects a caller-supplied commandId', () async {
      final sender = FakeCommandSender();
      final client = LiveClient.withOpener(
        (_) => const Stream.empty(),
        command: sender.send,
      );
      final suppliedId = UuidValue.fromString(
        '00000000-0000-7000-8000-000000000001',
      );
      await client.command(
        channel: 'demo',
        codec: codec,
        command: 'first',
        anonymousParticipantId: 'a',
        commandId: suppliedId,
      );
      expect(sender.requests.single.commandId, suppliedId);
    });

    test('command without transport throws StateError', () async {
      final client = LiveClient.withOpener((_) => const Stream.empty());
      expect(
        () => client.command(
          channel: 'demo',
          codec: codec,
          command: 'first',
          anonymousParticipantId: 'a',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'command with rejected receipt and null message uses default text',
      () async {
        final client = LiveClient.withOpener(
          (_) => const Stream.empty(),
          command: (value) async => LiveCommandReceipt(
            commandId: value.commandId,
            accepted: false,
          ),
        );
        try {
          await client.command(
            channel: 'demo',
            codec: codec,
            command: 'first',
            anonymousParticipantId: 'a',
          );
          fail('Expected LiveCommandFailure');
        } on LiveCommandFailure catch (failure) {
          expect(failure.message, 'Command rejected.');
        }
      },
    );

    test('command propagates receipt.eventCursor untouched', () async {
      final client = LiveClient.withOpener(
        (_) => const Stream.empty(),
        command: (value) async => LiveCommandReceipt(
          commandId: value.commandId,
          accepted: true,
          eventCursor: 42,
        ),
      );
      final receipt = await client.command(
        channel: 'demo',
        codec: codec,
        command: 'first',
        anonymousParticipantId: 'a',
      );
      expect(receipt.eventCursor, 42);
    });

    test('command without anonymousParticipantId omits the field from the '
        'request', () async {
      late LiveCommandRequest request;
      final client = LiveClient.withOpener(
        (_) => const Stream.empty(),
        command: (value) async {
          request = value;
          return LiveCommandReceipt(commandId: value.commandId, accepted: true);
        },
      );
      await client.command(
        channel: 'demo',
        codec: codec,
        command: 'first',
      );
      expect(request.anonymousParticipantId, isNull);
      // The JSON omits the field when null.
      expect(request.toJson().containsKey('anonymousParticipantId'), isFalse);
    });

    test(
      'LiveCommandFailure toString returns "LiveCommandFailure: <message>"',
      () {
        const failure = LiveCommandFailure('boom');
        expect(failure.toString(), 'LiveCommandFailure: boom');
      },
    );
  });
}

String _encode(String title) => '{"title":"$title"}';
