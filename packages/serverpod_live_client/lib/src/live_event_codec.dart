/// Converts one explicit application event type to and from JSON text.
class LiveEventCodec<T> {
  /// Creates a codec for [eventType].
  const LiveEventCodec({
    required this.eventType,
    required this.encode,
    required this.decode,
  });

  /// Stable, application-defined event discriminator.
  final String eventType;

  /// Serializes an application value to JSON text.
  final String Function(T value) encode;

  /// Deserializes JSON text from a durable event.
  final T Function(String payloadJson) decode;
}
