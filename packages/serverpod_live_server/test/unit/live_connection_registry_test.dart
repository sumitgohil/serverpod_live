import 'dart:async';

import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:serverpod_live_server/src/generated/protocol.dart';
import 'package:serverpod_live_server/src/services/live_connection_registry.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';

void main() {
  group('LiveConnectionRegistry', () {
    test(
      'replay handoff discards queued duplicate frames and preserves order',
      () async {
        final registry = LiveConnectionRegistry();
        final subscriber = registry.add('board:demo');
        final frames = <LiveFrame>[];
        final subscription = subscriber.controller.stream.listen(frames.add);

        registry
          ..publish(_event(1))
          ..publish(_event(2));
        subscriber
          ..discardPendingThrough(1)
          ..addReplay(_event(1))
          ..synchronized(1);
        await Future<void>.delayed(Duration.zero);

        expect(
          frames.map((frame) => frame.event?.cursor).whereType<int>(),
          [1, 2],
        );

        await registry.remove('board:demo', subscriber);
        await subscription.cancel();
      },
    );

    test('removing the last listener closes its stream', () async {
      final registry = LiveConnectionRegistry();
      final subscriber = registry.add('board:demo');
      final done = Completer<void>();
      final subscription = subscriber.controller.stream.listen(
        (_) {},
        onDone: done.complete,
      );

      await registry.remove('board:demo', subscriber);
      await done.future;
      await subscription.cancel();
    });

    test('publish before synchronized queues frames; synchronized drains in '
        'cursor order', () async {
      final registry = LiveConnectionRegistry();
      final subscriber = registry.add('board:demo');
      final frames = <LiveFrame>[];
      final subscription = subscriber.controller.stream.listen(frames.add);

      registry.publish(makeEvent(cursor: 5));
      registry.publish(makeEvent(cursor: 6));
      // Nothing has been emitted yet because the subscriber is not "ready".
      expect(frames, isEmpty);

      subscriber.synchronized(4);
      await Future<void>.delayed(Duration.zero);

      expect(
        frames.map((frame) => frame.event?.cursor).whereType<int>(),
        [5, 6],
      );
      expect(
        frames
            .lastWhere((frame) => frame.kind == LiveFrameKind.synchronized)
            .cursor,
        4,
      );

      await registry.remove('board:demo', subscriber);
      await subscription.cancel();
    });

    test('addEvent after synchronized delivers synchronously through the '
        'controller', () async {
      final registry = LiveConnectionRegistry();
      final subscriber = registry.add('board:demo');
      final frames = <LiveFrame>[];
      final subscription = subscriber.controller.stream.listen(frames.add);

      subscriber.synchronized(0);
      registry.publish(makeEvent(cursor: 1));
      // The controller is sync, so the frame is observable without flushing.
      expect(frames.map((f) => f.event?.cursor).whereType<int>(), [1]);

      await registry.remove('board:demo', subscriber);
      await subscription.cancel();
    });

    test('discardPendingThrough removes only frames whose cursor is at or '
        'before the bound', () async {
      final registry = LiveConnectionRegistry();
      final subscriber = registry.add('board:demo');
      final frames = <LiveFrame>[];
      final subscription = subscriber.controller.stream.listen(frames.add);

      registry
        ..publish(makeEvent(cursor: 1))
        ..publish(makeEvent(cursor: 2))
        ..publish(makeEvent(cursor: 3));
      subscriber.discardPendingThrough(1);

      subscriber.synchronized(0);
      await Future<void>.delayed(Duration.zero);
      expect(
        frames.map((frame) => frame.event?.cursor).whereType<int>(),
        [2, 3],
      );

      await registry.remove('board:demo', subscriber);
      await subscription.cancel();
    });

    test('addEvent after close is ignored safely', () async {
      final registry = LiveConnectionRegistry();
      final subscriber = registry.add('board:demo');
      final frames = <LiveFrame>[];
      final subscription = subscriber.controller.stream.listen(frames.add);

      subscriber.synchronized(0);
      await registry.remove('board:demo', subscriber);
      await Future<void>.delayed(Duration.zero);

      expect(() => subscriber.addEvent(makeEvent(cursor: 99)), returnsNormally);
      await subscription.cancel();
    });

    test('multiple subscribers on the same channel each receive broadcast '
        'events', () async {
      final registry = LiveConnectionRegistry();
      final a = registry.add('board:demo');
      final b = registry.add('board:demo');
      final aFrames = <LiveFrame>[];
      final bFrames = <LiveFrame>[];
      final aSub = a.controller.stream.listen(aFrames.add);
      final bSub = b.controller.stream.listen(bFrames.add);

      a.synchronized(0);
      b.synchronized(0);
      registry.publish(makeEvent(cursor: 1));
      expect(aFrames.map((f) => f.event?.cursor).whereType<int>(), [1]);
      expect(bFrames.map((f) => f.event?.cursor).whereType<int>(), [1]);

      await registry.remove('board:demo', a);
      await registry.remove('board:demo', b);
      await aSub.cancel();
      await bSub.cancel();
    });

    test('removing one subscriber does not close the others on the same '
        'channel', () async {
      final registry = LiveConnectionRegistry();
      final a = registry.add('board:demo');
      final b = registry.add('board:demo');
      var aDone = false;
      var bDone = false;
      final aSub = a.controller.stream.listen(
        (_) {},
        onDone: () => aDone = true,
      );
      final bSub = b.controller.stream.listen(
        (_) {},
        onDone: () => bDone = true,
      );

      await registry.remove('board:demo', a);
      await Future<void>.delayed(Duration.zero);
      expect(aDone, isTrue);
      expect(bDone, isFalse);

      await registry.remove('board:demo', b);
      await Future<void>.delayed(Duration.zero);
      expect(bDone, isTrue);
      await aSub.cancel();
      await bSub.cancel();
    });

    test('publishing to a channel without subscribers is a no-op', () {
      final registry = LiveConnectionRegistry();
      expect(() => registry.publish(makeEvent(cursor: 1)), returnsNormally);
    });

    test(
      'resyncRequired emits a terminal frame and closes the stream',
      () async {
        final registry = LiveConnectionRegistry();
        final subscriber = registry.add('board:demo');
        final frames = <LiveFrame>[];
        final done = Completer<void>();
        final subscription = subscriber.controller.stream.listen(
          (frame) => frames.add(frame),
          onDone: done.complete,
        );

        subscriber.resyncRequired('history trimmed');
        await done.future;

        expect(frames, hasLength(1));
        expect(frames.last.kind, LiveFrameKind.resyncRequired);
        expect(frames.last.message, 'history trimmed');
        await subscription.cancel();
      },
    );

    test(
      'authorizationDenied emits a terminal frame and closes the stream',
      () async {
        final registry = LiveConnectionRegistry();
        final subscriber = registry.add('board:demo');
        final frames = <LiveFrame>[];
        final done = Completer<void>();
        final subscription = subscriber.controller.stream.listen(
          (frame) => frames.add(frame),
          onDone: done.complete,
        );

        subscriber.authorizationDenied();
        await done.future;

        expect(frames, hasLength(1));
        expect(frames.last.kind, LiveFrameKind.authorizationDenied);
        await subscription.cancel();
      },
    );
  });
}

LiveEvent _event(int cursor) => LiveEvent(
  eventId: UuidValue.fromString(
    '00000000-0000-7000-8000-00000000000$cursor',
  ),
  channel: 'board:demo',
  cursor: cursor,
  eventType: 'board.cards',
  payloadJson: '{}',
  createdAt: DateTime.utc(2026),
);
