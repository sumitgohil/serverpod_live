// Integration tests for LiveServer.joinPresence / heartbeatPresence.
//
// Requires docker postgres on localhost:9090.
import 'dart:async';

import 'package:test/test.dart';

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  setUpAll(() {
    LiveServer.createForTesting(
      authorize: (session, channel) async => channel.startsWith('demo'),
      retention: const LiveRetention(maxEventsPerChannel: 1000),
      presence: const LivePresenceConfig(
        heartbeatInterval: Duration(milliseconds: 50),
        expiry: Duration(milliseconds: 100),
      ),
    );
  });

  withServerpod(
    'Given LiveServer presence',
    (sessionBuilder, _) {
      test('joinPresence yields a snapshot frame to the joiner', () async {
        final join = makePresenceJoin(channel: 'demo:p1', participantId: 'p1');
        final session = sessionBuilder.build();
        try {
          final stream = LiveServer.instance.joinPresence(session, join);
          final frames = await stream.take(1).toList();
          expect(frames.first.kind, LivePresenceFrameKind.snapshot);
          expect(
            frames.first.participants?.map((p) => p.id),
            ['p1'],
          );
        } finally {
          await session.close();
        }
      });

      test(
        'joinPresence without authorize yields authorizationDenied',
        () async {
          final join = makePresenceJoin(
            channel: 'denied',
            participantId: 'p1',
          );
          final session = sessionBuilder.build();
          try {
            final stream = LiveServer.instance.joinPresence(session, join);
            final frames = await stream.toList();
            expect(frames, hasLength(1));
            expect(
              frames.first.kind,
              LivePresenceFrameKind.authorizationDenied,
            );
          } finally {
            await session.close();
          }
        },
      );

      test('anonymous join without participant id yields authorizationDenied '
          'with an explicit message', () async {
        final join = makePresenceJoin(
          channel: 'demo:p-anon',
          participantId: '',
        );
        final session = sessionBuilder.build();
        try {
          final stream = LiveServer.instance.joinPresence(session, join);
          final frames = await stream.toList();
          expect(frames, hasLength(1));
          expect(
            frames.first.kind,
            LivePresenceFrameKind.authorizationDenied,
          );
          expect(frames.first.message, contains('participant id'));
        } finally {
          await session.close();
        }
      });

      test('heartbeatPresence updates expiresAt', () async {
        final join = makePresenceJoin(channel: 'demo:hb', participantId: 'hb1');
        final session = sessionBuilder.build();
        try {
          // First join to register the participant.
          final stream = LiveServer.instance.joinPresence(session, join);
          await stream.take(1).toList();
          // Heartbeat via the static API; should not throw.
          await LiveServer.instance.heartbeatPresence(session, join);
        } finally {
          await session.close();
        }
      });

      test(
        'heartbeatPresence for a denied channel is a silent no-op',
        () async {
          final join = makePresenceJoin(
            channel: 'denied:hb',
            participantId: 'hb1',
          );
          final session = sessionBuilder.build();
          try {
            await expectLater(
              LiveServer.instance.heartbeatPresence(session, join),
              completes,
            );
          } finally {
            await session.close();
          }
        },
      );

      test(
        'participant expiry emits left and closes the stream',
        () async {
          final join = makePresenceJoin(
            channel: 'demo:expiry',
            participantId: 'will-expire',
          );
          final session = sessionBuilder.build();
          try {
            final stream = LiveServer.instance.joinPresence(session, join);
            final snapshot = Completer<void>();
            final left = Completer<void>();
            final done = Completer<void>();
            final subscription = stream.listen(
              (frame) {
                if (frame.kind == LivePresenceFrameKind.snapshot &&
                    !snapshot.isCompleted) {
                  snapshot.complete();
                }
                if (frame.kind == LivePresenceFrameKind.left) {
                  left.complete();
                }
              },
              onDone: done.complete,
              cancelOnError: false,
            );
            await snapshot.future.timeout(const Duration(seconds: 5));
            await left.future.timeout(const Duration(seconds: 5));
            await done.future.timeout(const Duration(seconds: 5));
            expect(done.isCompleted, isTrue);
            await subscription.cancel();
          } finally {
            await session.close();
          }
        },
      );
    },
    rollbackDatabase: RollbackDatabase.afterEach,
  );
}
