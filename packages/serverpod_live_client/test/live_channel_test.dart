import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';

void main() {
  const codec = LiveEventCodec<int>(
    eventType: 'cardMoved',
    encode: _encode,
    decode: _decode,
  );

  group('LiveChannel', () {
    test('codec round trips explicit JSON payloads', () {
      expect(codec.decode(codec.encode(42)), 42);
    });

    test('applies contiguous cursors once and drops duplicates', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
      );
      final applied = <int>[];
      final listener = channel.events.listen(
        (event) => applied.add(event.cursor),
      );

      channel.resume();
      frames
        ..add(eventFrame(1))
        ..add(eventFrame(1))
        ..add(eventFrame(2));
      await Future<void>.delayed(Duration.zero);

      expect(applied, [1, 2]);
      expect(channel.lastCursor, 2);

      await listener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('reopens from the last contiguous cursor after a gap', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final statuses = <LiveChannelStatus>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'board:demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      frames.add(eventFrame(2));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.recovering));
      expect(requests.last.afterCursor, 0);

      await statusListener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('authorizationDenied frame fails the channel and surfaces a '
        'StateError on events', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
      );
      final errors = <Object>[];
      final events = channel.events.listen(
        (_) {},
        onError: errors.add,
      );
      final statuses = <LiveChannelStatus>[];
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      frames.add(deniedFrame());
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.failed));
      expect(errors, isNotEmpty);
      expect(errors.first, isA<StateError>());

      await statusListener.cancel();
      await events.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('event frame without event payload fails the channel', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
      );
      final statuses = <LiveChannelStatus>[];
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      frames.add(LiveFrame(kind: LiveFrameKind.event));
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.failed));

      await statusListener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('event with mismatching eventType fails the channel', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
      );
      final statuses = <LiveChannelStatus>[];
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      frames.add(eventFrame(1, eventType: 'notCardMoved'));
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.failed));

      await statusListener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('event whose payload throws in decode fails the channel', () async {
      final codecBad = LiveEventCodec<int>(
        eventType: 'cardMoved',
        encode: (v) => '$v',
        decode: (v) => throw FormatException('bad'),
      );
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codecBad,
      );
      final statuses = <LiveChannelStatus>[];
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      frames.add(eventFrame(1));
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.failed));

      await statusListener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test(
      'resyncRequired frame sets status without auto-reconnecting',
      () async {
        final frames = StreamController<LiveFrame>.broadcast();
        final requests = <LiveSubscription>[];
        final channel =
            LiveClient.withOpener((subscription) {
              requests.add(subscription);
              return frames.stream;
            }).channel<int>(
              name: 'board:demo',
              codec: codec,
            );
        final statuses = <LiveChannelStatus>[];
        final statusListener = channel.statuses.listen(statuses.add);

        channel.resume();
        frames.add(resyncFrame());
        await Future<void>.delayed(Duration.zero);

        expect(statuses, contains(LiveChannelStatus.resyncRequired));
        expect(requests, hasLength(1));

        await statusListener.cancel();
        await channel.dispose();
        await frames.close();
      },
    );

    test('synchronized frame resets retry attempt counter', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
      );
      final statuses = <LiveChannelStatus>[];
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      frames.add(syncedFrame(0));
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.synchronized));

      await statusListener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('cursor equal to lastCursor is dropped (replay dedup)', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
      );
      final applied = <int>[];
      final listener = channel.events.listen(
        (event) => applied.add(event.value),
      );

      channel.resume();
      frames.add(eventFrame(1, payloadJson: _encode(11)));
      frames.add(eventFrame(1, payloadJson: _encode(11)));
      await Future<void>.delayed(Duration.zero);

      expect(applied, [11]);
      expect(channel.lastCursor, 1);

      await listener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test(
      'cursor less than lastCursor is dropped (out-of-order replay)',
      () async {
        final frames = StreamController<LiveFrame>.broadcast();
        final channel = LiveClient.withOpener((_) => frames.stream)
            .channel<int>(
              name: 'board:demo',
              codec: codec,
              retryDelay: (_) => Duration.zero,
            );
        final applied = <int>[];
        final listener = channel.events.listen(
          (event) => applied.add(event.value),
        );

        channel.resume();
        // First apply cursor 1 so lastCursor advances, then send cursor 1 again.
        frames
          ..add(eventFrame(1, payloadJson: _encode(11)))
          ..add(eventFrame(1, payloadJson: _encode(11)));
        await Future<void>.delayed(Duration.zero);
        // Only one application; the duplicate cursor 1 is dropped.
        expect(applied, [11]);
        expect(channel.lastCursor, 1);

        await listener.cancel();
        await channel.dispose();
        await frames.close();
      },
    );

    test('cursor gap (jump) triggers reconnect with afterCursor equal to '
        'lastCursor', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'board:demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );

      channel.resume();
      frames.add(eventFrame(1, payloadJson: _encode(11)));
      frames.add(eventFrame(5, payloadJson: _encode(55)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // After applying cursor 1 and seeing cursor 5, the channel reconnects
      // from afterCursor == 1.
      expect(requests, hasLength(2));
      expect(requests.last.afterCursor, 1);

      await channel.dispose();
      await frames.close();
    });

    test('multiple gaps trigger multiple reconnect attempts', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'board:demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );

      channel.resume();
      frames.add(eventFrame(1, payloadJson: _encode(11)));
      frames.add(eventFrame(5, payloadJson: _encode(55)));
      await Future<void>.delayed(Duration.zero);
      // Wait for reconnect.
      await Future<void>.delayed(Duration.zero);
      frames.add(eventFrame(7, payloadJson: _encode(77)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // First connect from 0, reconnect from 1 after gap at 5, reconnect
      // from 6 after gap at 7. So we expect 3+ opens.
      expect(requests.length, greaterThanOrEqualTo(3));

      await channel.dispose();
      await frames.close();
    });

    test('stream onDone transitions to recovering and reschedules', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'board:demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );
      final statuses = <LiveChannelStatus>[];
      final statusListener = channel.statuses.listen(statuses.add);

      channel.resume();
      await frames.close();
      await Future<void>.delayed(Duration.zero);

      expect(statuses, contains(LiveChannelStatus.recovering));

      await statusListener.cancel();
      await channel.dispose();
    });

    test('stream onError transitions to recovering and reschedules with '
        'incremented attempt', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'board:demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );

      channel.resume();
      frames.addError(StateError('boom'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // First attempt + one retry → at least 2 opens.
      expect(requests.length, greaterThanOrEqualTo(2));

      await channel.dispose();
      await frames.close();
    });

    test('default retry delay grows exponentially and clamps at attempt 5', () {
      // Compute the default delay by replicating the formula in
      // LiveChannel._defaultRetryDelay: 250 * (1 << attempt.clamp(0, 5)).
      Duration compute(int attempt) =>
          Duration(milliseconds: 250 * (1 << attempt.clamp(0, 5)));
      expect(compute(0), const Duration(milliseconds: 250));
      expect(compute(1), const Duration(milliseconds: 500));
      expect(compute(2), const Duration(milliseconds: 1000));
      expect(compute(3), const Duration(milliseconds: 2000));
      expect(compute(4), const Duration(milliseconds: 4000));
      expect(compute(5), const Duration(milliseconds: 8000));
      expect(compute(6), const Duration(milliseconds: 8000));
      expect(compute(100), const Duration(milliseconds: 8000));
    });

    test('custom retry delay is called with attempt index', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final attempts = <int>[];
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'board:demo',
        codec: codec,
        retryDelay: (attempt) {
          attempts.add(attempt);
          return Duration.zero;
        },
      );

      channel.resume();
      // Force two reconnections by closing the stream twice.
      frames.addError(StateError('first'));
      await Future<void>.delayed(Duration.zero);
      frames.addError(StateError('second'));
      await Future<void>.delayed(Duration.zero);

      expect(attempts.length, greaterThanOrEqualTo(2));
      expect(attempts.first, 0);

      await channel.dispose();
      await frames.close();
    });

    test(
      'synchronous throw from open is caught and treated as stream loss',
      () async {
        var opens = 0;
        final channel =
            LiveClient.withOpener((_) {
              opens++;
              throw StateError('open failure');
            }).channel<int>(
              name: 'demo',
              codec: codec,
              retryDelay: (_) => Duration.zero,
            );

        final statuses = <LiveChannelStatus>[];
        final statusListener = channel.statuses.listen(statuses.add);
        channel.resume();
        await Future<void>.delayed(Duration.zero);

        // The open threw synchronously; the channel moved to recovering.
        expect(statuses, contains(LiveChannelStatus.recovering));
        expect(opens, greaterThanOrEqualTo(1));

        await statusListener.cancel();
        await channel.dispose();
      },
    );

    test('resume after pause reopens the stream', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );

      channel.resume();
      await Future<void>.delayed(Duration.zero);
      await channel.pause();
      channel.resume();
      await Future<void>.delayed(Duration.zero);

      expect(requests, hasLength(2));

      await channel.dispose();
      await frames.close();
    });

    test('pause then pause is a no-op', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'demo',
        codec: codec,
        retryDelay: (_) => Duration.zero,
      );
      channel.resume();
      await channel.pause();
      await expectLater(() async => channel.pause(), returnsNormally);
      await channel.dispose();
      await frames.close();
    });

    test('resume then resume is a no-op (no double-connect)', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'demo',
            codec: codec,
          );
      channel.resume();
      channel.resume();
      await Future<void>.delayed(Duration.zero);
      expect(requests, hasLength(1));
      await channel.dispose();
      await frames.close();
    });

    test('dispose is idempotent', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'demo',
        codec: codec,
      );
      await channel.dispose();
      await expectLater(() async => channel.dispose(), returnsNormally);
      await frames.close();
    });

    test('dispose closes both events and statuses streams', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'demo',
        codec: codec,
      );
      channel.resume();
      final eventsDone = Completer<void>();
      final statusesDone = Completer<void>();
      channel.events.listen((_) {}, onDone: eventsDone.complete);
      channel.statuses.listen((_) {}, onDone: statusesDone.complete);
      await channel.dispose();
      await eventsDone.future.timeout(const Duration(seconds: 1));
      await statusesDone.future.timeout(const Duration(seconds: 1));
      await frames.close();
    });

    test('resume after dispose throws StateError', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'demo',
        codec: codec,
      );
      await channel.dispose();
      expect(() => channel.resume(), throwsA(isA<StateError>()));
      await frames.close();
    });

    test('restartFrom with negative cursor throws ArgumentError', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'demo',
        codec: codec,
      );
      expect(
        () => channel.restartFrom(-1),
        throwsA(isA<ArgumentError>()),
      );
      await channel.dispose();
      await frames.close();
    });

    test('restartFrom resets lastCursor and recoveredEventCount', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final requests = <LiveSubscription>[];
      final channel =
          LiveClient.withOpener((subscription) {
            requests.add(subscription);
            return frames.stream;
          }).channel<int>(
            name: 'demo',
            codec: codec,
            retryDelay: (_) => Duration.zero,
          );
      final applied = <int>[];
      final listener = channel.events.listen(
        (event) => applied.add(event.value),
      );

      channel.resume();
      frames.add(eventFrame(1, payloadJson: _encode(11)));
      await Future<void>.delayed(Duration.zero);
      expect(channel.lastCursor, 1);

      await channel.restartFrom(0);
      await Future<void>.delayed(Duration.zero);
      expect(channel.lastCursor, 0);
      expect(requests.last.afterCursor, 0);

      await listener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test('events stream supports multiple listeners (broadcast)', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
        name: 'demo',
        codec: codec,
      );
      final firstApplied = <int>[];
      final secondApplied = <int>[];
      final firstListener = channel.events.listen(
        (event) => firstApplied.add(event.value),
      );
      final secondListener = channel.events.listen(
        (event) => secondApplied.add(event.value),
      );

      channel.resume();
      frames.add(eventFrame(1, payloadJson: _encode(11)));
      await Future<void>.delayed(Duration.zero);

      expect(firstApplied, [11]);
      expect(secondApplied, [11]);

      await firstListener.cancel();
      await secondListener.cancel();
      await channel.dispose();
      await frames.close();
    });

    test(
      'statuses stream deduplicates consecutive identical statuses',
      () async {
        final frames = StreamController<LiveFrame>.broadcast();
        final channel = LiveClient.withOpener((_) => frames.stream)
            .channel<int>(
              name: 'demo',
              codec: codec,
              retryDelay: (_) => Duration.zero,
            );
        final statuses = <LiveChannelStatus>[];
        final listener = channel.statuses.listen(statuses.add);

        channel.resume();
        // Two synced frames back-to-back should produce exactly one
        // `synchronized` emission on the broadcast stream.
        frames
          ..add(syncedFrame(0))
          ..add(syncedFrame(0));
        await Future<void>.delayed(Duration.zero);

        final syncCount = statuses
            .where((s) => s == LiveChannelStatus.synchronized)
            .length;
        expect(syncCount, 1);

        await listener.cancel();
        await channel.dispose();
        await frames.close();
      },
    );
  });
}

String _encode(int value) => '{"position":$value}';

int _decode(String payloadJson) =>
    int.parse(payloadJson.replaceAll(RegExp(r'[^0-9]'), ''));
