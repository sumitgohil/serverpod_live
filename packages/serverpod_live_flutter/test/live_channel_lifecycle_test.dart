import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:serverpod_live_flutter/serverpod_live_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pauses in the background and resumes in the foreground', (
    tester,
  ) async {
    final channel =
        LiveClient.withOpener(
          (_) => Stream<LiveFrame>.multi((_) {}),
        ).channel<String>(
          name: 'board:demo',
          codec: LiveEventCodec(
            eventType: 'cardMoved',
            encode: _encode,
            decode: _decode,
          ),
        );
    final lifecycle = LiveChannelLifecycle()..register(channel);

    channel.resume();
    expect(channel.status, LiveChannelStatus.connected);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(channel.status, LiveChannelStatus.paused);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(channel.status, LiveChannelStatus.connected);

    await lifecycle.dispose();
  });

  testWidgets('manages registered collections and presence resources', (
    tester,
  ) async {
    final frames = StreamController<LiveFrame>.broadcast();
    final collection = LiveClient.withOpener((_) => frames.stream)
        .collection<String>(
          channel: 'board:demo:cards',
          codec: LiveCollectionCodec(
            eventType: 'board.cards',
            encode: _encodeMutation,
            decode: _decodeMutation,
          ),
          loadSnapshot: () async =>
              const LiveCollectionSnapshot(items: [], cursor: 0),
          itemId: (item) => item,
        );
    var presenceOpens = 0;
    final presence = LivePresence.withTransport(
      join: LivePresenceJoin(
        channel: 'board:demo',
        participantId: 'client-a',
        displayName: 'Client A',
      ),
      open: (_) {
        presenceOpens++;
        return const Stream.empty();
      },
      heartbeat: (_) async {},
    );
    final lifecycle = LiveChannelLifecycle()
      ..registerCollection(collection)
      ..registerPresence(presence);

    await collection.start();
    presence.start();
    await tester.pump();
    lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(collection.status, LiveChannelStatus.paused);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(collection.status, LiveChannelStatus.connected);
    expect(presenceOpens, 2);

    await tester.pump();
    unawaited(lifecycle.dispose());
  });

  testWidgets('unregister removes the resource from subsequent pause/resume '
      'cycles', (tester) async {
    final channel =
        LiveClient.withOpener(
          (_) => Stream<LiveFrame>.multi((_) {}),
        ).channel<String>(
          name: 'board:demo',
          codec: LiveEventCodec(
            eventType: 'cardMoved',
            encode: (v) => v,
            decode: (v) => v,
          ),
        );
    final lifecycle = LiveChannelLifecycle()..register(channel);
    channel.resume();
    await tester.pump();
    expect(channel.status, LiveChannelStatus.connected);

    lifecycle.unregister(channel);
    lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    // Channel was unregistered, so lifecycle no longer pauses it.
    expect(channel.status, LiveChannelStatus.connected);

    await lifecycle.dispose();
    await channel.dispose();
  });

  testWidgets('register on a disposed lifecycle throws StateError', (
    tester,
  ) async {
    final lifecycle = LiveChannelLifecycle();
    await lifecycle.dispose();
    final channel = LiveClient.withOpener((_) => const Stream.empty())
        .channel<String>(
          name: 'demo',
          codec: LiveEventCodec(
            eventType: 'demo',
            encode: (v) => v,
            decode: (v) => v,
          ),
        );
    expect(() => lifecycle.register(channel), throwsA(isA<StateError>()));
    expect(
      () => lifecycle.registerCollection(_dummyCollection()),
      throwsA(isA<StateError>()),
    );
    expect(
      () => lifecycle.registerPresence(_dummyPresence()),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('inactive, hidden, detached lifecycle states all pause', (
    tester,
  ) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.detached,
    ]) {
      final channel =
          LiveClient.withOpener(
            (_) => Stream<LiveFrame>.multi((_) {}),
          ).channel<String>(
            name: 'demo-$state',
            codec: LiveEventCodec(
              eventType: 'demo',
              encode: (v) => v,
              decode: (v) => v,
            ),
          );
      final lifecycle = LiveChannelLifecycle()..register(channel);
      channel.resume();
      await tester.pump();
      expect(channel.status, LiveChannelStatus.connected);

      lifecycle.didChangeAppLifecycleState(state);
      await tester.pump();
      expect(
        channel.status,
        LiveChannelStatus.paused,
        reason: 'state $state should pause',
      );
      await lifecycle.dispose();
      await channel.dispose();
    }
  });

  testWidgets('resumed after inactive transitions the channel back to '
      'connected', (tester) async {
    final channel =
        LiveClient.withOpener(
          (_) => Stream<LiveFrame>.multi((_) {}),
        ).channel<String>(
          name: 'demo',
          codec: LiveEventCodec(
            eventType: 'demo',
            encode: (v) => v,
            decode: (v) => v,
          ),
        );
    final lifecycle = LiveChannelLifecycle()..register(channel);
    channel.resume();
    await tester.pump();

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.inactive);
    await tester.pump();
    expect(channel.status, LiveChannelStatus.paused);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(channel.status, LiveChannelStatus.connected);

    await lifecycle.dispose();
  });

  testWidgets('registering the same channel twice is idempotent (Set)', (
    tester,
  ) async {
    final channel = LiveClient.withOpener((_) => const Stream.empty())
        .channel<String>(
          name: 'demo',
          codec: LiveEventCodec(
            eventType: 'demo',
            encode: (v) => v,
            decode: (v) => v,
          ),
        );
    final lifecycle = LiveChannelLifecycle()
      ..register(channel)
      ..register(channel);
    // Register is idempotent because the underlying container is a Set.
    await tester.pump();
    await lifecycle.dispose();
    await channel.dispose();
  });

  testWidgets('dispose is idempotent', (tester) async {
    final lifecycle = LiveChannelLifecycle();
    await lifecycle.dispose();
    await expectLater(() async => lifecycle.dispose(), returnsNormally);
  });
}

LiveCollection<String> _dummyCollection() {
  return LiveClient.withOpener((_) => const Stream.empty()).collection<String>(
    channel: 'demo',
    codec: LiveCollectionCodec(
      eventType: 'demo',
      encode: (_) => '{}',
      decode: (_) => const LiveCollectionMutation.remove(itemId: 'x'),
    ),
    loadSnapshot: () async =>
        const LiveCollectionSnapshot<String>(items: [], cursor: 0),
    itemId: (item) => item,
  );
}

LivePresence _dummyPresence() {
  return LivePresence.withTransport(
    join: LivePresenceJoin(channel: 'demo', displayName: 'x'),
    open: (_) => const Stream.empty(),
    heartbeat: (_) async {},
  );
}

String _encode(String value) => value;

String _decode(String value) => value;

String _encodeMutation(LiveCollectionMutation<String> mutation) =>
    mutation.itemId;

LiveCollectionMutation<String> _decodeMutation(String value) =>
    LiveCollectionMutation.remove(itemId: value);
