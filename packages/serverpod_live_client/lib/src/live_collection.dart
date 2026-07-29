import 'dart:async';

import 'live_channel.dart';
import 'live_channel_status.dart';
import 'live_event_codec.dart';

/// Snapshot data needed to begin a resumable collection subscription.
class LiveCollectionSnapshot<T> {
  /// Creates a collection snapshot at [cursor].
  const LiveCollectionSnapshot({required this.items, required this.cursor});

  /// Items in their authoritative snapshot order.
  final List<T> items;

  /// Durable cursor represented by [items].
  final int cursor;
}

/// The operation represented by a durable collection mutation.
enum LiveCollectionMutationKind { insert, update, remove }

/// One authoritative collection item mutation.
class LiveCollectionMutation<T> {
  /// Creates an insert or update mutation.
  const LiveCollectionMutation.upsert({
    required this.kind,
    required this.itemId,
    required this.item,
  }) : assert(kind != LiveCollectionMutationKind.remove);

  /// Creates a remove mutation.
  const LiveCollectionMutation.remove({required this.itemId})
    : kind = LiveCollectionMutationKind.remove,
      item = null;

  /// Insert, update, or remove.
  final LiveCollectionMutationKind kind;

  /// Stable item identity.
  final String itemId;

  /// Item value for insert and update operations.
  final T? item;
}

/// Maintains an ordered local view from snapshots and durable mutations.
class LiveCollection<T> {
  /// Creates a collection backed by [channel].
  LiveCollection({
    required LiveChannel<LiveCollectionMutation<T>> channel,
    required Future<LiveCollectionSnapshot<T>> Function() loadSnapshot,
    required String Function(T item) itemId,
    int Function(T left, T right)? compare,
  }) : _channel = channel,
       _loadSnapshot = loadSnapshot,
       _itemId = itemId,
       _compare = compare;

  final LiveChannel<LiveCollectionMutation<T>> _channel;
  final Future<LiveCollectionSnapshot<T>> Function() _loadSnapshot;
  final String Function(T item) _itemId;
  final int Function(T left, T right)? _compare;
  final Map<String, T> _itemsById = {};
  final StreamController<List<T>> _changes =
      StreamController<List<T>>.broadcast();
  StreamSubscription<LiveChannelEvent<LiveCollectionMutation<T>>>? _events;
  StreamSubscription<LiveChannelStatus>? _statuses;
  bool _started = false;

  /// Ordered immutable collection items.
  List<T> get items => List.unmodifiable(_orderedItems());

  /// Emits an immutable item list after every authoritative change.
  Stream<List<T>> get changes => _changes.stream;

  /// Delegates lifecycle state from the underlying durable channel.
  LiveChannelStatus get status => _channel.status;

  /// Last durable cursor applied by the collection.
  int get lastCursor => _channel.lastCursor;

  /// Number of collection mutations applied during recovery.
  int get recoveredEventCount => _channel.recoveredEventCount;

  /// Loads a snapshot and starts or refreshes the durable subscription.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _events = _channel.events.listen((event) {
      _apply(event.value);
      _emit();
    });
    _statuses = _channel.statuses.listen((status) {
      if (status == LiveChannelStatus.resyncRequired) {
        unawaited(refresh());
      }
    });
    await refresh();
  }

  /// Reloads the authoritative snapshot and resumes from its cursor.
  Future<void> refresh() async {
    final snapshot = await _loadSnapshot();
    _itemsById
      ..clear()
      ..addEntries(snapshot.items.map((item) => MapEntry(_itemId(item), item)));
    _emit();
    await _channel.restartFrom(snapshot.cursor);
  }

  /// Pauses durable mutation delivery without clearing local state.
  Future<void> pause() => _channel.pause();

  /// Resumes durable mutation delivery from the last contiguous cursor.
  void resume() => _channel.resume();

  /// Releases channel and listener resources.
  Future<void> dispose() async {
    await _events?.cancel();
    await _statuses?.cancel();
    await _channel.dispose();
    await _changes.close();
  }

  void _apply(LiveCollectionMutation<T> mutation) {
    switch (mutation.kind) {
      case LiveCollectionMutationKind.insert:
      case LiveCollectionMutationKind.update:
        _itemsById[mutation.itemId] = mutation.item!;
      case LiveCollectionMutationKind.remove:
        _itemsById.remove(mutation.itemId);
    }
  }

  List<T> _orderedItems() {
    final items = _itemsById.values.toList();
    final compare = _compare;
    if (compare != null) items.sort(compare);
    return items;
  }

  void _emit() => _changes.add(List.unmodifiable(_orderedItems()));
}

/// Creates an event codec for a collection's durable mutation payloads.
class LiveCollectionCodec<T> extends LiveEventCodec<LiveCollectionMutation<T>> {
  /// Creates a codec from explicit collection mutation JSON conversion.
  const LiveCollectionCodec({
    required super.eventType,
    required super.encode,
    required super.decode,
  });
}
