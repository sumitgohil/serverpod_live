import 'dart:async';

import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:serverpod_live_server/src/generated/protocol.dart';
import 'package:serverpod_live_server/src/services/live_connection_registry.dart';
import 'package:test/test.dart';

void main() {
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
}

LiveEvent _event(int cursor) => LiveEvent(
  eventId: UuidValue.fromString('00000000-0000-7000-8000-00000000000$cursor'),
  channel: 'board:demo',
  cursor: cursor,
  eventType: 'board.cards',
  payloadJson: '{}',
  createdAt: DateTime.utc(2026),
);
