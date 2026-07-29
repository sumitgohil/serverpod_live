// Integration tests for the generated LiveEndpoint wiring.
//
// Requires docker postgres on localhost:9090.
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../unit/test_helpers.dart';
import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  setUpAll(() {
    LiveServer.createForTesting(
      authorize: (session, channel) async => channel.startsWith('demo'),
      presence: tinyPresence(),
    );
  });

  withServerpod(
    'Given the generated live endpoint',
    (sessionBuilder, endpoints) {
      test('subscribe streams frames through the endpoint', () async {
        final channel = 'demo:wiring-sub-${Uuid().v4()}';
        await publishOne(sessionBuilder, channel);

        final frames = await endpoints.live
            .subscribe(
              sessionBuilder,
              makeSubscription(channel: channel, afterCursor: 0),
            )
            .take(2)
            .toList();
        expect(
          frames.any((f) => f.kind == LiveFrameKind.synchronized),
          isTrue,
        );
      });

      test('command returns a typed receipt through the endpoint', () async {
        LiveServer.instance.commands.register(
          commandType: 'demo.endpoint',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async =>
              const LiveCommandResult.accepted(),
        );
        final receipt = await endpoints.live.command(
          sessionBuilder,
          makeCommandRequest(commandType: 'demo.endpoint'),
        );
        expect(receipt.accepted, isTrue);
      });

      test(
        'joinPresence streams a snapshot frame through the endpoint',
        () async {
          final join = makePresenceJoin(
            channel: 'demo:wiring-join',
            participantId: 'p1',
          );
          final frames = await endpoints.live
              .joinPresence(sessionBuilder, join)
              .take(1)
              .toList();
          expect(frames.first.kind, LivePresenceFrameKind.snapshot);
        },
      );

      test('heartbeatPresence completes for a joined participant', () async {
        final join = makePresenceJoin(
          channel: 'demo:wiring-hb',
          participantId: 'hb',
        );
        await expectLater(
          endpoints.live.heartbeatPresence(sessionBuilder, join),
          completes,
        );
      });
    },
    rollbackDatabase: RollbackDatabase.afterEach,
  );
}
