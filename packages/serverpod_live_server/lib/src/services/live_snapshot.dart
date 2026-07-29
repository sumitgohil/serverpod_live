/// An application snapshot paired with the durable cursor it represents.
class LiveSnapshot<T> {
  /// Creates a snapshot at [cursor].
  const LiveSnapshot({required this.value, required this.cursor});

  /// Application-defined snapshot value.
  final T value;

  /// Durable cursor captured after [value] was read.
  final int cursor;
}
