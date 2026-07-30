import 'package:serverpod/serverpod.dart';

/// Publishes a serialized live update to Serverpod's global message bus.
///
/// The interface is intentionally small so hosts can observe or test Redis
/// delivery without coupling durable writes to a particular Redis client.
abstract interface class LiveMessagePublisher {
  /// Posts [message] to [topic] and returns whether the broker accepted it.
  Future<bool> post(String topic, SerializableModel message);
}

/// A [LiveMessagePublisher] backed by Serverpod's public [MessageCentral].
class ServerpodLiveMessagePublisher implements LiveMessagePublisher {
  /// Creates a publisher using the process-wide [messageCentral].
  ServerpodLiveMessagePublisher(this._messageCentral);

  final MessageCentral _messageCentral;

  @override
  Future<bool> post(String topic, SerializableModel message) {
    return _messageCentral.postMessage(topic, message, global: true);
  }
}

/// Receives a Redis fan-out failure after its durable event has committed.
///
/// The callback must not throw. A failed fan-out is recoverable because
/// clients replay persisted events from their saved cursor on reconnect.
typedef LiveFanoutErrorHandler =
    void Function(
      Object error,
      StackTrace stackTrace,
    );
