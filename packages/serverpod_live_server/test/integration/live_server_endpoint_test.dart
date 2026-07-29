// Integration tests for LiveServer.subscribe / publish / snapshot / etc.
//
// Requires docker postgres on localhost:9090. Run with:
//   dart test --tags integration
import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../unit/test_helpers.dart';
import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late LiveServer live;

  setUpAll(() {
    live = LiveServer.createForTesting(
      authorize: (session, channel) async => channel.startsWith('demo'),
      retention: const LiveRetention(maxEventsPerChannel: 1000),
      presence: tinyPresence(),
    );
  });

  withServerpod(
    'Given LiveServer',
    (sessionBuilder, _) {
      test(
        'subscribe without authorization yields a terminal denial frame',
        () async {
          final session = sessionBuilder.build();
          try {
            final frames = await live
                .subscribe(
                  session,
                  LiveSubscription(channel: 'denied', afterCursor: 0),
                )
                .toList();
            expect(frames, hasLength(1));
            expect(frames.single.kind, LiveFrameKind.authorizationDenied);
          } finally {
            await session.close();
          }
        },
      );

      test(
        'publish then subscribe replays the event and emits synchronized',
        () async {
          final channel = 'demo:replay-${Uuid().v4()}';
          final published = await publishOne(sessionBuilder, channel);

          final session = sessionBuilder.build();
          try {
            final frames = await live
                .subscribe(
                  session,
                  LiveSubscription(channel: channel, afterCursor: 0),
                )
                .take(2)
                .toList();
            final cursors = frames
                .where((f) => f.kind == LiveFrameKind.event)
                .map((f) => f.event?.cursor)
                .whereType<int>()
                .toList();
            expect(cursors, contains(published.cursor));
            expect(
              frames
                  .lastWhere((f) => f.kind == LiveFrameKind.synchronized)
                  .cursor,
              published.cursor,
            );
          } finally {
            await session.close();
          }
        },
      );

      test('publish two events then subscribe from cursor=0 replays both '
          'in cursor order; no duplicates', () async {
        final channel = 'demo:order-${Uuid().v4()}';
        final first = await publishOne(sessionBuilder, channel);
        final second = await publishOne(sessionBuilder, channel);

        final session = sessionBuilder.build();
        try {
          final frames = await live
              .subscribe(
                session,
                LiveSubscription(channel: channel, afterCursor: 0),
              )
              .take(3)
              .toList();
          final eventCursors = frames
              .where((f) => f.kind == LiveFrameKind.event)
              .map((f) => f.event?.cursor)
              .whereType<int>()
              .toList();
          expect(eventCursors, [first.cursor, second.cursor]);
        } finally {
          await session.close();
        }
      });

      test('publish three events then subscribe from cursor=2 replays only '
          'the last and synchronizes', () async {
        final channel = 'demo:from-cursor-${Uuid().v4()}';
        await publishOne(sessionBuilder, channel);
        await publishOne(sessionBuilder, channel);
        final last = await publishOne(sessionBuilder, channel);

        final session = sessionBuilder.build();
        try {
          final frames = await live
              .subscribe(
                session,
                LiveSubscription(
                  channel: channel,
                  afterCursor: last.cursor - 1,
                ),
              )
              .take(2)
              .toList();
          final eventCursors = frames
              .where((f) => f.kind == LiveFrameKind.event)
              .map((f) => f.event?.cursor)
              .whereType<int>()
              .toList();
          expect(eventCursors, [last.cursor]);
        } finally {
          await session.close();
        }
      });

      test('replay on an empty channel synchronizes at cursor zero', () async {
        final channel = 'demo:empty-${Uuid().v4()}';
        final session = sessionBuilder.build();
        try {
          final frames = await live
              .subscribe(
                session,
                LiveSubscription(channel: channel, afterCursor: 0),
              )
              .take(1)
              .toList();
          expect(
            frames.any((f) => f.kind == LiveFrameKind.resyncRequired),
            isFalse,
          );
          expect(
            frames
                .lastWhere((f) => f.kind == LiveFrameKind.synchronized)
                .cursor,
            0,
          );
        } finally {
          await session.close();
        }
      });

      test('executeCommand with no registered handler persists a rejected '
          'receipt for idempotent retries', () async {
        final session = sessionBuilder.build();
        try {
          final receipt = await live.executeCommand(
            session,
            makeCommandRequest(commandType: 'unknown.command'),
          );
          expect(receipt.accepted, isFalse);
          expect(receipt.message, 'Unknown command type.');
        } finally {
          await session.close();
        }
      });

      test('executeCommand with anonymous and empty participant id returns '
          'rejected receipt without persisting', () async {
        final session = sessionBuilder.build();
        try {
          final receipt = await live.executeCommand(
            session,
            makeCommandRequest(
              commandType: 'demo.command',
              anonymousParticipantId: '',
            ),
          );
          expect(receipt.accepted, isFalse);
          expect(
            receipt.message,
            'Anonymous commands require a participant id.',
          );
        } finally {
          await session.close();
        }
      });

      test('snapshot returns value and cursor; subsequent publish raises '
          'the cursor', () async {
        final channel = 'demo:snapshot-${Uuid().v4()}';
        final session = sessionBuilder.build();
        try {
          final snapshot = await live.snapshot<String>(
            session,
            channel: channel,
            read: (_) async => 'value',
          );
          expect(snapshot.value, 'value');
          expect(snapshot.cursor, 0);

          final published = await publishOne(sessionBuilder, channel);
          final next = await live.currentCursor(session, channel);
          expect(next, published.cursor);
        } finally {
          await session.close();
        }
      });

      test('currentCursor returns 0 for unknown channel', () async {
        final session = sessionBuilder.build();
        try {
          final cursor = await live.currentCursor(
            session,
            'demo:unknown-${Uuid().v4()}',
          );
          expect(cursor, 0);
        } finally {
          await session.close();
        }
      });

      test(
        'snapshot and currentCursor reject an unauthorized channel',
        () async {
          final session = sessionBuilder.build();
          var readCalled = false;
          try {
            await expectLater(
              live.snapshot<String>(
                session,
                channel: 'denied:snapshot',
                read: (_) async {
                  readCalled = true;
                  return 'should not run';
                },
              ),
              throwsA(isA<StateError>()),
            );
            await expectLater(
              live.currentCursor(session, 'denied:cursor'),
              throwsA(isA<StateError>()),
            );
            expect(readCalled, isFalse);
          } finally {
            await session.close();
          }
        },
      );

      test('subscriber cancellation completes cleanly', () async {
        final channel = 'demo:disconnect-${Uuid().v4()}';
        await publishOne(sessionBuilder, channel);
        final session = sessionBuilder.build();
        try {
          final subscription = live
              .subscribe(
                session,
                LiveSubscription(channel: channel, afterCursor: 0),
              )
              .listen((_) {});
          await subscription.cancel();
        } finally {
          await session.close();
        }
      });

      test('two subscribers on the same channel both receive a fresh '
          'publish', () async {
        final channel = 'demo:broadcast-${Uuid().v4()}';
        final firstSession = sessionBuilder.build();
        final secondSession = sessionBuilder.build();
        try {
          final firstFrames = <LiveFrame>[];
          final secondFrames = <LiveFrame>[];
          final firstSynchronized = Completer<void>();
          final secondSynchronized = Completer<void>();
          final firstEvent = Completer<LiveFrame>();
          final secondEvent = Completer<LiveFrame>();
          final firstStream = live.subscribe(
            firstSession,
            LiveSubscription(channel: channel, afterCursor: 0),
          );
          final secondStream = live.subscribe(
            secondSession,
            LiveSubscription(channel: channel, afterCursor: 0),
          );

          final firstSubscription = firstStream.listen((frame) {
            firstFrames.add(frame);
            if (frame.kind == LiveFrameKind.synchronized &&
                !firstSynchronized.isCompleted) {
              firstSynchronized.complete();
            }
            if (frame.kind == LiveFrameKind.event && !firstEvent.isCompleted) {
              firstEvent.complete(frame);
            }
          });
          final secondSubscription = secondStream.listen((frame) {
            secondFrames.add(frame);
            if (frame.kind == LiveFrameKind.synchronized &&
                !secondSynchronized.isCompleted) {
              secondSynchronized.complete();
            }
            if (frame.kind == LiveFrameKind.event && !secondEvent.isCompleted) {
              secondEvent.complete(frame);
            }
          });
          await Future.wait([
            firstSynchronized.future,
            secondSynchronized.future,
          ]);

          final published = await publishOne(sessionBuilder, channel);
          expect(
            (await firstEvent.future.timeout(
              const Duration(seconds: 5),
            )).event?.cursor,
            published.cursor,
          );
          expect(
            (await secondEvent.future.timeout(
              const Duration(seconds: 5),
            )).event?.cursor,
            published.cursor,
          );
          await firstSubscription.cancel();
          await secondSubscription.cancel();
        } finally {
          await firstSession.close();
          await secondSession.close();
        }
      });

      test(
        'executeCommand idempotent replay returns the original receipt',
        () async {
          live.commands.register(
            commandType: 'demo.idempotent',
            authorize: (session, request) async => true,
            handle: (session, request, transaction) async =>
                const LiveCommandResult.accepted(),
          );

          final request = makeCommandRequest(commandType: 'demo.idempotent');
          final firstSession = sessionBuilder.build();
          final firstReceipt = await live.executeCommand(firstSession, request);
          await firstSession.close();

          final secondSession = sessionBuilder.build();
          try {
            final secondReceipt = await live.executeCommand(
              secondSession,
              request,
            );
            expect(secondReceipt.commandId, firstReceipt.commandId);
            expect(secondReceipt.accepted, firstReceipt.accepted);
          } finally {
            await secondSession.close();
          }
        },
      );

      test('register twice for the same commandType throws StateError', () {
        live.commands.register(
          commandType: 'demo.duplicate',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async =>
              const LiveCommandResult.accepted(),
        );
        expect(
          () => live.commands.register(
            commandType: 'demo.duplicate',
            authorize: (session, request) async => true,
            handle: (session, request, transaction) async =>
                const LiveCommandResult.accepted(),
          ),
          throwsA(isA<StateError>()),
        );
      });

      test('register with empty commandType throws ArgumentError', () {
        expect(
          () => live.commands.register(
            commandType: '',
            authorize: (session, request) async => true,
            handle: (session, request, transaction) async =>
                const LiveCommandResult.accepted(),
          ),
          throwsA(isA<ArgumentError>()),
        );
      });

      test(
        'an unknown command remains rejected after its type is registered',
        () async {
          final request = makeCommandRequest(
            commandType: 'demo.late-register',
          );
          final firstSession = sessionBuilder.build();
          try {
            final first = await live.executeCommand(firstSession, request);
            expect(first.accepted, isFalse);
            expect(first.message, 'Unknown command type.');
          } finally {
            await firstSession.close();
          }

          live.commands.register(
            commandType: 'demo.late-register',
            authorize: (session, request) async => true,
            handle: (session, request, transaction) async =>
                const LiveCommandResult.accepted(
                  message: 'now registered',
                ),
          );

          final secondSession = sessionBuilder.build();
          try {
            final second = await live.executeCommand(secondSession, request);
            expect(second.accepted, isFalse);
            expect(second.message, 'Unknown command type.');
          } finally {
            await secondSession.close();
          }
        },
      );

      test('retention prunes events older than maxEventsPerChannel', () async {
        final server = LiveServer.createForTesting(
          authorize: (session, channel) async => true,
          retention: const LiveRetention(maxEventsPerChannel: 2),
          presence: tinyPresence(),
        );
        final channel = 'demo:retention-${Uuid().v4()}';
        await publishOne(sessionBuilder, channel);
        await publishOne(sessionBuilder, channel);
        await publishOne(sessionBuilder, channel);

        final session = sessionBuilder.build();
        try {
          final remaining = await LiveDurableEvent.db.find(
            session,
            where: (t) => t.channel.equals(channel),
            orderBy: (t) => t.cursor,
          );
          // Only the newest 2 are retained.
          expect(remaining, hasLength(2));
          expect(remaining.first.cursor, 2);
          expect(remaining.last.cursor, 3);

          final frames = await server
              .subscribe(
                session,
                LiveSubscription(channel: channel, afterCursor: 0),
              )
              .take(1)
              .toList();
          expect(frames, hasLength(1));
          expect(frames.single.kind, LiveFrameKind.resyncRequired);
        } finally {
          await session.close();
        }
      });

      test(
        'concurrent same-channel publishes allocate every cursor once',
        () async {
          final channel = 'demo:concurrent-${Uuid().v4()}';
          final events = await Future.wait(
            List.generate(12, (_) => publishOne(sessionBuilder, channel)),
          );

          final cursors = events.map((event) => event.cursor).toList()..sort();
          expect(cursors, List.generate(12, (index) => index + 1));
        },
      );
    },
    rollbackDatabase: RollbackDatabase.afterEach,
  );
}
