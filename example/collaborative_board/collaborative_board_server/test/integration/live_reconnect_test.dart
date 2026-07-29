import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart' as client;
import 'package:serverpod_live_server/serverpod_live_server.dart'
    as server
    hide Endpoints, Protocol;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  late server.LiveServer live;

  setUpAll(() {
    live = server.LiveServer.createForTesting(
      authorize: (session, channel) async => channel == 'board:reconnect',
    );
  });

  withServerpod('Given a real durable reconnect', (sessionBuilder, _) {
    test('replays exactly once after the client channel reconnects', () async {
      final channel =
          client.LiveClient.withOpener(
            (subscription) => _open(
              sessionBuilder,
              live,
              subscription,
            ).map(_toClientFrame),
          ).channel<int>(
            name: 'board:reconnect',
            codec: const client.LiveEventCodec(
              eventType: 'test.event',
              encode: _encode,
              decode: _decode,
            ),
            retryDelay: (_) => Duration.zero,
          );
      final applied = <int>[];
      final events = channel.events.listen(
        (event) => applied.add(event.cursor),
      );
      final synchronized = channel.statuses.firstWhere(
        (status) => status == client.LiveChannelStatus.synchronized,
      );

      channel.resume();
      await synchronized;
      await channel.pause();

      final publishSession = sessionBuilder.build();
      try {
        await live.publish(
          publishSession,
          channel: 'board:reconnect',
          eventType: 'test.event',
          payloadJson: '{}',
          mutate: (_) async {},
        );
      } finally {
        await publishSession.close();
      }

      final recovered = channel.events.first;
      channel.resume();
      final replay = await recovered;

      expect(replay.cursor, 1);
      expect(applied, [1]);
      expect(channel.lastCursor, 1);

      await events.cancel();
      await channel.dispose();
    });
  });
}

Stream<server.LiveFrame> _open(
  TestSessionBuilder sessionBuilder,
  server.LiveServer live,
  client.LiveSubscription subscription,
) async* {
  final session = sessionBuilder.build();
  try {
    yield* live.subscribe(
      session,
      server.LiveSubscription(
        channel: subscription.channel,
        afterCursor: subscription.afterCursor,
      ),
    );
  } finally {
    await session.close();
  }
}

client.LiveFrame _toClientFrame(server.LiveFrame frame) => client.LiveFrame(
  kind: switch (frame.kind) {
    server.LiveFrameKind.event => client.LiveFrameKind.event,
    server.LiveFrameKind.synchronized => client.LiveFrameKind.synchronized,
    server.LiveFrameKind.resyncRequired => client.LiveFrameKind.resyncRequired,
    server.LiveFrameKind.authorizationDenied =>
      client.LiveFrameKind.authorizationDenied,
  },
  event: frame.event == null
      ? null
      : client.LiveEvent(
          eventId: client.UuidValue.fromString(frame.event!.eventId.toString()),
          channel: frame.event!.channel,
          cursor: frame.event!.cursor,
          eventType: frame.event!.eventType,
          payloadJson: frame.event!.payloadJson,
          createdAt: frame.event!.createdAt,
        ),
  cursor: frame.cursor,
  message: frame.message,
);

String _encode(int value) => '{}';

int _decode(String payload) => 1;
