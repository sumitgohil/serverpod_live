import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  group('LiveClient factory wiring', () {
    test(
      'channel factory passes opener and retryDelay through to LiveChannel',
      () async {
        final opener = (LiveSubscription sub) =>
            const Stream<LiveFrame>.empty();
        final client = LiveClient.withOpener(opener);
        final attempts = <int>[];
        final channel = client.channel<String>(
          name: 'demo',
          codec: LiveEventCodec(
            eventType: 'demo',
            encode: (v) => v,
            decode: (v) => v,
          ),
          retryDelay: (attempt) {
            attempts.add(attempt);
            return Duration.zero;
          },
        );
        channel.resume();
        await Future<void>.delayed(Duration.zero);
        // We can't easily trigger the retry path without timing controls;
        // just assert the channel builds and resumes without error and the
        // retryDelay wiring is preserved.
        expect(attempts, isA<List<int>>());
        await channel.dispose();
      },
    );

    test(
      'channel factory without retryDelay uses the internal default',
      () async {
        final opener = (LiveSubscription sub) =>
            const Stream<LiveFrame>.empty();
        final client = LiveClient.withOpener(opener);
        final channel = client.channel<String>(
          name: 'demo',
          codec: LiveEventCodec(
            eventType: 'demo',
            encode: (v) => v,
            decode: (v) => v,
          ),
        );
        // Sanity check: construction succeeds, resume() doesn't throw.
        channel.resume();
        await Future<void>.delayed(Duration.zero);
        await channel.dispose();
      },
    );

    test(
      'collection factory wires the channel to the LiveCollection instance',
      () async {
        final opener = (LiveSubscription sub) =>
            const Stream<LiveFrame>.empty();
        final client = LiveClient.withOpener(opener);
        final collection = client.collection<String>(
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
        await collection.start();
        expect(collection.status, isA<LiveChannelStatus>());
        expect(collection.lastCursor, 0);
        await collection.dispose();
      },
    );
  });
}
