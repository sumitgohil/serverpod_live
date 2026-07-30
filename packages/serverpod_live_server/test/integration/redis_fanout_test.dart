import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Given Redis-backed LiveServer instances',
    (sessionBuilder, _) {
      test(
        'a durable event published by one instance reaches another',
        () async {
          final source = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final target = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final channel = 'redis:event-${Uuid().v4()}';
          final targetSession = sessionBuilder.build();
          final sourceSession = sessionBuilder.build();
          final synchronized = Completer<void>();
          final received = Completer<LiveEvent>();
          final subscription = target
              .subscribe(
                targetSession,
                LiveSubscription(channel: channel, afterCursor: 0),
              )
              .listen((frame) {
                if (frame.kind == LiveFrameKind.synchronized &&
                    !synchronized.isCompleted) {
                  synchronized.complete();
                }
                final event = frame.event;
                if (frame.kind == LiveFrameKind.event &&
                    event != null &&
                    !received.isCompleted) {
                  received.complete(event);
                }
              });
          try {
            await synchronized.future.timeout(const Duration(seconds: 5));
            final published = await source.publish(
              sourceSession,
              channel: channel,
              eventType: 'redis.test',
              payloadJson: '{"source":"a"}',
              mutate: (_) async {},
            );
            final delivered = await received.future.timeout(
              const Duration(seconds: 5),
            );
            expect(delivered.eventId, published.eventId);
            expect(delivered.cursor, published.cursor);
          } finally {
            await subscription.cancel();
            await targetSession.close();
            await sourceSession.close();
          }
        },
      );

      test('publish commits without waiting for a slow Redis broker', () async {
        final publisher = _BlockingPublisher();
        final source = LiveServer.createForTesting(
          authorize: (session, channel) async => channel.startsWith('redis:'),
          deliveryMode: LiveDeliveryMode.redis,
          redisFanout: const LiveRedisFanoutConfig(
            maxAttempts: 1,
            deliveryTimeout: Duration(seconds: 5),
          ),
          messagePublisher: publisher,
        );
        final session = sessionBuilder.build();
        try {
          final event = await source
              .publish(
                session,
                channel: 'redis:slow-broker-${Uuid().v4()}',
                eventType: 'redis.slow',
                payloadJson: '{}',
                mutate: (_) async {},
              )
              .timeout(const Duration(seconds: 1));

          expect(event.cursor, 1);
          await publisher.started.future.timeout(const Duration(seconds: 1));
          expect(publisher.completed, isFalse);
        } finally {
          publisher.release.complete();
          await publisher.finished.future.timeout(const Duration(seconds: 1));
          await session.close();
        }
      });

      test(
        'presence heartbeats from one instance update another roster',
        () async {
          final source = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final target = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final channel = 'redis:presence-${Uuid().v4()}';
          final targetSession = sessionBuilder.build();
          final sourceSession = sessionBuilder.build();
          final targetSnapshot = Completer<void>();
          final sourceSeen = Completer<void>();
          final targetSubscription = target
              .joinPresence(
                targetSession,
                makePresenceJoin(
                  channel: channel,
                  participantId: 'target',
                  displayName: 'Target',
                ),
              )
              .listen((frame) {
                if (frame.kind == LivePresenceFrameKind.snapshot &&
                    !targetSnapshot.isCompleted) {
                  targetSnapshot.complete();
                }
                if (frame.participant?.id == 'source' &&
                    !sourceSeen.isCompleted) {
                  sourceSeen.complete();
                }
              });
          StreamSubscription<LivePresenceFrame>? sourceSubscription;
          try {
            await targetSnapshot.future.timeout(const Duration(seconds: 5));
            sourceSubscription = source
                .joinPresence(
                  sourceSession,
                  makePresenceJoin(
                    channel: channel,
                    participantId: 'source',
                    displayName: 'Source',
                  ),
                )
                .listen((_) {});
            await sourceSeen.future.timeout(const Duration(seconds: 5));
          } finally {
            await sourceSubscription?.cancel();
            await targetSubscription.cancel();
            await targetSession.close();
            await sourceSession.close();
          }
        },
      );

      test('remote presence expires when its heartbeats stop', () async {
        const presence = LivePresenceConfig(
          heartbeatInterval: Duration(milliseconds: 100),
          expiry: Duration(milliseconds: 400),
        );
        final source = LiveServer.createForTesting(
          authorize: (session, channel) async => channel.startsWith('redis:'),
          deliveryMode: LiveDeliveryMode.redis,
          presence: presence,
        );
        final target = LiveServer.createForTesting(
          authorize: (session, channel) async => channel.startsWith('redis:'),
          deliveryMode: LiveDeliveryMode.redis,
          presence: presence,
        );
        final channel = 'redis:presence-expiry-${Uuid().v4()}';
        final targetSession = sessionBuilder.build();
        final sourceSession = sessionBuilder.build();
        final targetSnapshot = Completer<void>();
        final sourceEntered = Completer<void>();
        final sourceLeft = Completer<void>();
        final targetJoin = makePresenceJoin(
          channel: channel,
          participantId: 'target',
          displayName: 'Target',
        );
        final targetSubscription = target
            .joinPresence(
              targetSession,
              targetJoin,
            )
            .listen((frame) {
              if (frame.kind == LivePresenceFrameKind.snapshot &&
                  !targetSnapshot.isCompleted) {
                targetSnapshot.complete();
              }
              if (frame.participant?.id != 'source') return;
              if ((frame.kind == LivePresenceFrameKind.entered ||
                      frame.kind == LivePresenceFrameKind.updated) &&
                  !sourceEntered.isCompleted) {
                sourceEntered.complete();
              }
              if (frame.kind == LivePresenceFrameKind.left &&
                  !sourceLeft.isCompleted) {
                sourceLeft.complete();
              }
            });
        StreamSubscription<LivePresenceFrame>? sourceSubscription;
        Timer? targetHeartbeat;
        try {
          await targetSnapshot.future.timeout(const Duration(seconds: 5));
          targetHeartbeat = Timer.periodic(
            const Duration(milliseconds: 75),
            (_) => target.heartbeatPresence(targetSession, targetJoin),
          );
          sourceSubscription = source
              .joinPresence(
                sourceSession,
                makePresenceJoin(
                  channel: channel,
                  participantId: 'source',
                  displayName: 'Source',
                ),
              )
              .listen((_) {});
          await sourceEntered.future.timeout(const Duration(seconds: 5));
          await sourceLeft.future.timeout(const Duration(seconds: 5));
        } finally {
          targetHeartbeat?.cancel();
          await sourceSubscription?.cancel();
          await targetSubscription.cancel();
          await targetSession.close();
          await sourceSession.close();
        }
      });

      test('independent instances allocate unique ordered cursors', () async {
        final first = LiveServer.createForTesting(
          authorize: (session, channel) async => channel.startsWith('redis:'),
          deliveryMode: LiveDeliveryMode.redis,
        );
        final second = LiveServer.createForTesting(
          authorize: (session, channel) async => channel.startsWith('redis:'),
          deliveryMode: LiveDeliveryMode.redis,
        );
        final channel = 'redis:cursor-${Uuid().v4()}';
        final firstSession = sessionBuilder.build();
        final secondSession = sessionBuilder.build();
        try {
          final events = await Future.wait([
            first.publish(
              firstSession,
              channel: channel,
              eventType: 'redis.cursor',
              payloadJson: '{"instance":"first"}',
              mutate: (_) async {},
            ),
            second.publish(
              secondSession,
              channel: channel,
              eventType: 'redis.cursor',
              payloadJson: '{"instance":"second"}',
              mutate: (_) async {},
            ),
          ]);
          final cursors = events.map((event) => event.cursor).toList()..sort();
          expect(cursors, [1, 2]);
        } finally {
          await firstSession.close();
          await secondSession.close();
        }
      });

      test(
        'a third instance replays multi-publisher events by cursor',
        () async {
          final firstPublisher = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final secondPublisher = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final replayingInstance = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final channel = 'redis:multi-publisher-replay-${Uuid().v4()}';
          final firstSession = sessionBuilder.build();
          final secondSession = sessionBuilder.build();
          final replaySession = sessionBuilder.build();
          try {
            final first = await firstPublisher.publish(
              firstSession,
              channel: channel,
              eventType: 'redis.replay',
              payloadJson: '{"publisher":"first"}',
              mutate: (_) async {},
            );
            final second = await secondPublisher.publish(
              secondSession,
              channel: channel,
              eventType: 'redis.replay',
              payloadJson: '{"publisher":"second"}',
              mutate: (_) async {},
            );

            final frames = await replayingInstance
                .subscribe(
                  replaySession,
                  LiveSubscription(channel: channel, afterCursor: 0),
                )
                .take(3)
                .toList();

            expect(
              frames
                  .where((frame) => frame.kind == LiveFrameKind.event)
                  .map((frame) => frame.event!.cursor),
              [first.cursor, second.cursor],
            );
            expect(frames.last.kind, LiveFrameKind.synchronized);
            expect(frames.last.cursor, second.cursor);
          } finally {
            await firstSession.close();
            await secondSession.close();
            await replaySession.close();
          }
        },
      );

      test(
        'a reconnect on another instance replays missed events in order',
        () async {
          final source = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final target = LiveServer.createForTesting(
            authorize: (session, channel) async => channel.startsWith('redis:'),
            deliveryMode: LiveDeliveryMode.redis,
          );
          final channel = 'redis:replay-${Uuid().v4()}';
          final sourceSession = sessionBuilder.build();
          final targetSession = sessionBuilder.build();
          try {
            final first = await source.publish(
              sourceSession,
              channel: channel,
              eventType: 'redis.replay',
              payloadJson: '{"index":1}',
              mutate: (_) async {},
            );
            final second = await source.publish(
              sourceSession,
              channel: channel,
              eventType: 'redis.replay',
              payloadJson: '{"index":2}',
              mutate: (_) async {},
            );
            final frames = await target
                .subscribe(
                  targetSession,
                  LiveSubscription(channel: channel, afterCursor: 0),
                )
                .take(3)
                .toList();
            expect(
              frames
                  .where((frame) => frame.kind == LiveFrameKind.event)
                  .map((frame) => frame.event!.cursor),
              [first.cursor, second.cursor],
            );
            expect(frames.last.kind, LiveFrameKind.synchronized);
            expect(frames.last.cursor, second.cursor);
          } finally {
            await sourceSession.close();
            await targetSession.close();
          }
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}

class _BlockingPublisher implements LiveMessagePublisher {
  final started = Completer<void>();
  final release = Completer<void>();
  final finished = Completer<void>();
  var completed = false;

  @override
  Future<bool> post(String topic, SerializableModel message) async {
    started.complete();
    await release.future;
    completed = true;
    finished.complete();
    return true;
  }
}
