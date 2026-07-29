import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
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
          return LiveCommandReceipt(commandId: value.commandId, accepted: true);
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
}

String _encode(String title) => '{"title":"$title"}';
