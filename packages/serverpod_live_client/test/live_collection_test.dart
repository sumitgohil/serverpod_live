import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  test('applies ordered insert update and remove mutations', () async {
    final frames = StreamController<LiveFrame>.broadcast();
    final collection = LiveClient.withOpener((_) => frames.stream)
        .collection<_Item>(
          channel: 'board:demo:cards',
          codec: LiveCollectionCodec(
            eventType: 'board.cards',
            encode: (_) => '',
            decode: _decode,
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
        ),
      )
      ..add(_frame(const LiveCollectionMutation.remove(itemId: 'b'), 3));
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
              decode: _decode,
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
}

LiveFrame _frame(LiveCollectionMutation<_Item> mutation, int cursor) =>
    LiveFrame(
      kind: LiveFrameKind.event,
      event: LiveEvent(
        eventId: UuidValue.fromString(
          '00000000-0000-7000-8000-00000000000$cursor',
        ),
        channel: 'board:demo:cards',
        cursor: cursor,
        eventType: 'board.cards',
        payloadJson: '$cursor',
        createdAt: DateTime.utc(2026),
      ),
    );

LiveCollectionMutation<_Item> _decode(String value) => switch (value) {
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
