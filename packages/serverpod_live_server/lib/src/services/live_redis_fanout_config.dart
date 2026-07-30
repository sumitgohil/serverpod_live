/// Configures asynchronous Redis fan-out after a durable event commits.
class LiveRedisFanoutConfig {
  /// Creates Redis delivery settings.
  const LiveRedisFanoutConfig({
    this.maxAttempts = 3,
    this.deliveryTimeout = const Duration(seconds: 2),
    this.initialRetryDelay = const Duration(milliseconds: 20),
  }) : assert(maxAttempts > 0);

  /// Maximum attempts for one Redis publication before reporting failure.
  final int maxAttempts;

  /// Maximum time a single Redis publication may occupy its channel queue.
  final Duration deliveryTimeout;

  /// Initial delay between retry attempts; later attempts back off exponentially.
  final Duration initialRetryDelay;

  /// Returns the delay after failed attempt [attempt].
  Duration retryDelay(int attempt) =>
      Duration(microseconds: initialRetryDelay.inMicroseconds * (1 << attempt));
}
