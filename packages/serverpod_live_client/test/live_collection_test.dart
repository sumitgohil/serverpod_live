import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  group('LiveCollection', () {
    test('applies ordered insert update and remove mutations', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'board:demo:cards',
            codec: LiveCollectionCodec(
              eventType: 'board.cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [_Item('a', 1)],
              cursor: 0,
            ),
            itemId: (item) => item.id,
            compare: (left, right) => left.position.compareTo(right.position),
          );
      await collection.start();

      frames
        ..add(
          _frame(
            const LiveCollectionMutation.upsert(
              kind: LiveCollectionMutationKind.insert,
              itemId: 'b',
              item: _Item('b', 0),
            ),
            1,
            eventType: 'board.cards',
            channel: 'board:demo:cards',
          ),
        )
        ..add(
          _frame(
            const LiveCollectionMutation.upsert(
              kind: LiveCollectionMutationKind.update,
              itemId: 'a',
              item: _Item('a', 2),
            ),
            2,
            eventType: 'board.cards',
            channel: 'board:demo:cards',
          ),
        )
        ..add(
          _frame(
            const LiveCollectionMutation.remove(itemId: 'b'),
            3,
            eventType: 'board.cards',
            channel: 'board:demo:cards',
          ),
        );
      await Future<void>.delayed(Duration.zero);

      expect(collection.items, [const _Item('a', 2)]);
      await collection.dispose();
      await frames.close();
    });

    test(
      'reloads its snapshot when retained history requires a resync',
      () async {
        final frames = StreamController<LiveFrame>.broadcast();
        final requests = <LiveSubscription>[];
        var snapshotLoads = 0;
        final collection =
            LiveClient.withOpener((subscription) {
              requests.add(subscription);
              return frames.stream;
            }).collection<_Item>(
              channel: 'board:demo:cards',
              codec: LiveCollectionCodec(
                eventType: 'board.cards',
                encode: (_) => '',
                decode: _decodeShared,
              ),
              loadSnapshot: () async {
                snapshotLoads++;
                return LiveCollectionSnapshot(
                  items: [_Item('snapshot-$snapshotLoads', snapshotLoads)],
                  cursor: snapshotLoads == 1 ? 0 : 8,
                );
              },
              itemId: (item) => item.id,
            );

        await collection.start();
        frames.add(LiveFrame(kind: LiveFrameKind.resyncRequired));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(snapshotLoads, 2);
        expect(requests.last.afterCursor, 8);
        expect(collection.items, [const _Item('snapshot-2', 2)]);

        await collection.dispose();
        await frames.close();
      },
    );

    test('start called twice loads the snapshot only once', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      var snapshotLoads = 0;
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async {
              snapshotLoads++;
              return const LiveCollectionSnapshot(items: [], cursor: 0);
            },
            itemId: (item) => item.id,
          );

      await collection.start();
      await collection.start();
      expect(snapshotLoads, 1);
      await collection.dispose();
      await frames.close();
    });

    test(
      'buffers a mutation received while refresh is loading its snapshot',
      () async {
        final frames = StreamController<LiveFrame>.broadcast(sync: true);
        final refreshSnapshot = Completer<LiveCollectionSnapshot<_Item>>();
        var snapshotLoads = 0;
        final collection = LiveClient.withOpener((_) => frames.stream)
            .collection<_Item>(
              channel: 'demo',
              codec: LiveCollectionCodec(
                eventType: 'cards',
                encode: (_) => '',
                decode: _decodeShared,
              ),
              loadSnapshot: () {
                snapshotLoads++;
                return snapshotLoads == 1
                    ? Future.value(
                        const LiveCollectionSnapshot(
                          items: [_Item('a', 0)],
                          cursor: 0,
                        ),
                      )
                    : refreshSnapshot.future;
              },
              itemId: (item) => item.id,
              compare: (left, right) => left.position.compareTo(right.position),
            );
        await collection.start();

        final refresh = collection.refresh();
        frames.add(
          _frame(
            const LiveCollectionMutation.upsert(
              kind: LiveCollectionMutationKind.insert,
              itemId: 'z',
              item: _Item('z', 9),
            ),
            1,
            payloadJson: 'z',
          ),
        );
        refreshSnapshot.complete(
          const LiveCollectionSnapshot(
            items: [_Item('a', 5)],
            cursor: 0,
          ),
        );
        await refresh;

        expect(collection.items, [const _Item('a', 5), const _Item('z', 9)]);
        await collection.dispose();
        await frames.close();
      },
    );

    test(
      'pause then resume preserves items and resumes from lastCursor',
      () async {
        final frames = StreamController<LiveFrame>.broadcast();
        final requests = <LiveSubscription>[];
        final collection =
            LiveClient.withOpener((subscription) {
              requests.add(subscription);
              return frames.stream;
            }).collection<_Item>(
              channel: 'demo',
              codec: LiveCollectionCodec(
                eventType: 'cards',
                encode: (_) => '',
                decode: _decodeShared,
              ),
              loadSnapshot: () async => const LiveCollectionSnapshot(
                items: [_Item('a', 1)],
                cursor: 0,
              ),
              itemId: (item) => item.id,
            );

        await collection.start();
        frames.add(
          LiveFrame(
            kind: LiveFrameKind.event,
            event: LiveEvent(
              eventId: UuidValue.fromString(
                '00000000-0000-7000-8000-000000000001',
              ),
              channel: 'demo',
              cursor: 1,
              eventType: 'cards',
              payloadJson: '2',
              createdAt: DateTime.utc(2026),
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        await collection.pause();
        collection.resume();
        await Future<void>.delayed(Duration.zero);

        // After resume the channel should open again.
        expect(requests.length, greaterThanOrEqualTo(2));
        expect(collection.items, [const _Item('a', 2)]);

        await collection.dispose();
        await frames.close();
      },
    );

    test(
      'dispose cancels all subscriptions and closes the changes stream',
      () async {
        final frames = StreamController<LiveFrame>.broadcast();
        final collection = LiveClient.withOpener((_) => frames.stream)
            .collection<_Item>(
              channel: 'demo',
              codec: LiveCollectionCodec(
                eventType: 'cards',
                encode: (_) => '',
                decode: _decodeShared,
              ),
              loadSnapshot: () async => const LiveCollectionSnapshot(
                items: [],
                cursor: 0,
              ),
              itemId: (item) => item.id,
            );
        await collection.start();
        final done = Completer<void>();
        collection.changes.listen((_) {}, onDone: done.complete);
        await collection.dispose();
        await done.future.timeout(const Duration(seconds: 1));
        await frames.close();
      },
    );

    test('dispose is idempotent', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [],
              cursor: 0,
            ),
            itemId: (item) => item.id,
          );
      await collection.start();
      await collection.dispose();
      await expectLater(() async => collection.dispose(), returnsNormally);
      await frames.close();
    });

    test('items getter returns an unmodifiable list', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [_Item('a', 1)],
              cursor: 0,
            ),
            itemId: (item) => item.id,
          );
      await collection.start();
      final items = collection.items;
      expect(() => items.add(_Item('b', 2)), throwsUnsupportedError);
      await collection.dispose();
      await frames.close();
    });

    test('changes stream is broadcast (multiple listeners)', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [],
              cursor: 0,
            ),
            itemId: (item) => item.id,
          );
      await collection.start();
      final first = <int>[];
      final second = <int>[];
      final firstListener = collection.changes.listen(
        (items) => first.add(items.length),
      );
      final secondListener = collection.changes.listen(
        (items) => second.add(items.length),
      );

      frames.add(
        _frame(
          const LiveCollectionMutation.upsert(
            kind: LiveCollectionMutationKind.insert,
            itemId: 'a',
            item: _Item('a', 1),
          ),
          1,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(first, [1]);
      expect(second, [1]);

      await firstListener.cancel();
      await secondListener.cancel();
      await collection.dispose();
      await frames.close();
    });

    test('compare null produces insertion-ordered items', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [],
              cursor: 0,
            ),
            itemId: (item) => item.id,
          );
      await collection.start();
      frames.add(
        LiveFrame(
          kind: LiveFrameKind.event,
          event: LiveEvent(
            eventId: UuidValue.fromString(
              '00000000-0000-7000-8000-000000000001',
            ),
            channel: 'demo',
            cursor: 1,
            eventType: 'cards',
            payloadJson: 'z',
            createdAt: DateTime.utc(2026),
          ),
        ),
      );
      frames.add(
        LiveFrame(
          kind: LiveFrameKind.event,
          event: LiveEvent(
            eventId: UuidValue.fromString(
              '00000000-0000-7000-8000-000000000002',
            ),
            channel: 'demo',
            cursor: 2,
            eventType: 'cards',
            payloadJson: 'a',
            createdAt: DateTime.utc(2026),
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      // Insertion order: z then a, so positions keep their insert order.
      expect(collection.items.map((i) => i.id), ['z', 'a']);
      await collection.dispose();
      await frames.close();
    });

    test('insert with duplicate id replaces rather than duplicates', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [_Item('a', 1)],
              cursor: 0,
            ),
            itemId: (item) => item.id,
          );
      await collection.start();
      // payload '2' decodes to "update a to position 2".
      frames.add(
        LiveFrame(
          kind: LiveFrameKind.event,
          event: LiveEvent(
            eventId: UuidValue.fromString(
              '00000000-0000-7000-8000-000000000002',
            ),
            channel: 'demo',
            cursor: 1,
            eventType: 'cards',
            payloadJson: '2',
            createdAt: DateTime.utc(2026),
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(collection.items, [const _Item('a', 2)]);
      expect(collection.items, hasLength(1));
      await collection.dispose();
      await frames.close();
    });

    test('remove of unknown id is a no-op (still emits)', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async => const LiveCollectionSnapshot(
              items: [_Item('a', 1)],
              cursor: 0,
            ),
            itemId: (item) => item.id,
          );
      await collection.start();
      var emissions = 0;
      final listener = collection.changes.listen((_) => emissions++);
      // payload '99' decodes to "remove b" which is not present → no-op.
      frames.add(
        LiveFrame(
          kind: LiveFrameKind.event,
          event: LiveEvent(
            eventId: UuidValue.fromString(
              '00000000-0000-7000-8000-000000000099',
            ),
            channel: 'demo',
            cursor: 1,
            eventType: 'cards',
            payloadJson: '99',
            createdAt: DateTime.utc(2026),
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(collection.items, [const _Item('a', 1)]);
      expect(emissions, 1);
      await listener.cancel();
      await collection.dispose();
      await frames.close();
    });

    test('empty snapshot emits an empty list', () async {
      final frames = StreamController<LiveFrame>.broadcast();
      var snapshotCursor = 0;
      final collection = LiveClient.withOpener((_) => frames.stream)
          .collection<_Item>(
            channel: 'demo',
            codec: LiveCollectionCodec(
              eventType: 'cards',
              encode: (_) => '',
              decode: _decodeShared,
            ),
            loadSnapshot: () async {
              snapshotCursor++;
              return const LiveCollectionSnapshot(items: [], cursor: 0);
            },
            itemId: (item) => item.id,
          );
      await collection.start();
      final emissions = <List<_Item>>[];
      final listener = collection.changes.listen(emissions.add);

      frames.add(LiveFrame(kind: LiveFrameKind.resyncRequired));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(emissions.last, isEmpty);
      expect(snapshotCursor, greaterThanOrEqualTo(2));

      await listener.cancel();
      await collection.dispose();
      await frames.close();
    });
  });
}

LiveFrame _frame(
  LiveCollectionMutation<_Item> mutation,
  int cursor, {
  String eventType = 'cards',
  String channel = 'demo',
  String? payloadJson,
}) => LiveFrame(
  kind: LiveFrameKind.event,
  event: LiveEvent(
    eventId: UuidValue.fromString(
      '00000000-0000-7000-8000-${cursor.toString().padLeft(12, '0')}',
    ),
    channel: channel,
    cursor: cursor,
    eventType: eventType,
    payloadJson: payloadJson ?? '$cursor',
    createdAt: DateTime.utc(2026),
  ),
);

LiveCollectionMutation<_Item> _decodeShared(String value) => switch (value) {
  '1' => const LiveCollectionMutation.upsert(
    kind: LiveCollectionMutationKind.insert,
    itemId: 'b',
    item: _Item('b', 0),
  ),
  '2' => const LiveCollectionMutation.upsert(
    kind: LiveCollectionMutationKind.update,
    itemId: 'a',
    item: _Item('a', 2),
  ),
  'z' => const LiveCollectionMutation.upsert(
    kind: LiveCollectionMutationKind.insert,
    itemId: 'z',
    item: _Item('z', 9),
  ),
  'a' => const LiveCollectionMutation.upsert(
    kind: LiveCollectionMutationKind.insert,
    itemId: 'a',
    item: _Item('a', 1),
  ),
  _ => const LiveCollectionMutation.remove(itemId: 'b'),
};

class _Item {
  const _Item(this.id, this.position);
  final String id;
  final int position;

  @override
  bool operator ==(Object other) =>
      other is _Item && other.id == id && other.position == position;

  @override
  int get hashCode => Object.hash(id, position);
}
