import 'dart:async';

import 'package:serverpod_live_server/src/services/live_channel_lock.dart';
import 'package:test/test.dart';

void main() {
  group('LiveChannelLock', () {
    test(
      'synchronized runs two closures on the same channel in FIFO order',
      () async {
        final lock = LiveChannelLock();
        final order = <int>[];
        final first = lock.synchronized('demo', () async {
          await Future<void>.delayed(Duration.zero);
          order.add(1);
          return 'first';
        });
        final second = lock.synchronized('demo', () async {
          order.add(2);
          return 'second';
        });
        await Future.wait([first, second]);
        expect(order, [1, 2]);
        expect(await first, 'first');
        expect(await second, 'second');
      },
    );

    test(
      'synchronized runs two closures on different channels in parallel',
      () async {
        final lock = LiveChannelLock();
        final aStarted = Completer<void>();
        final bStarted = Completer<void>();
        final release = Completer<void>();
        final first = lock.synchronized('a', () async {
          aStarted.complete();
          await release.future;
        });
        final second = lock.synchronized('b', () async {
          bStarted.complete();
          await release.future;
        });
        await Future.wait([aStarted.future, bStarted.future]);
        release.complete();
        await Future.wait([first, second]);
      },
    );

    test('synchronized releases the lock when an action throws', () async {
      final lock = LiveChannelLock();
      await expectLater(
        lock.synchronized('demo', () async {
          throw StateError('boom');
        }),
        throwsA(isA<StateError>()),
      );

      // Subsequent waiter should still run (lock is free again).
      final result = await lock.synchronized('demo', () async => 'recovered');
      expect(result, 'recovered');
    });

    test('returns the action result value', () async {
      final lock = LiveChannelLock();
      final result = await lock.synchronized('demo', () async => 42);
      expect(result, 42);
    });
  });
}
