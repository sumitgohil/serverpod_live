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
          codec: const LiveEventCodec(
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
          codec: const LiveCollectionCodec(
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
}

String _encode(String value) => value;

String _decode(String value) => value;

String _encodeMutation(LiveCollectionMutation<String> mutation) =>
    mutation.itemId;

LiveCollectionMutation<String> _decodeMutation(String value) =>
    LiveCollectionMutation.remove(itemId: value);
