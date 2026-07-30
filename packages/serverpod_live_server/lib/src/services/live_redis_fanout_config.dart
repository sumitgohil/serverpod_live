/// Configures asynchronous Redis fan-out after a durable event commits.
class LiveRedisFanoutConfig {
  /// Creates Redis delivery settings.
  const LiveRedisFanoutConfig({
    this.maxAttempts = 3,
    this.deliveryTimeout = const Duration(seconds: 2),
    this.totalDeliveryTimeout = const Duration(seconds: 5),
    this.initialRetryDelay = const Duration(milliseconds: 20),
    this.maxPendingMessagesPerTopic = 1024,
    this.reportUnhandledFailures = true,
  }) : assert(maxAttempts > 0);

  /// Maximum attempts for one Redis publication before reporting failure.
  final int maxAttempts;

  /// Maximum time a single Redis publication may occupy its channel queue.
  final Duration deliveryTimeout;

  /// Total time from enqueueing until a delivery succeeds or fails.
  ///
  /// This includes time waiting behind earlier messages on the same topic,
  /// every publication attempt, and retry delays.
  final Duration totalDeliveryTimeout;

  /// Initial delay between retry attempts; later attempts back off exponentially.
  final Duration initialRetryDelay;

  /// Maximum accepted-but-undelivered messages for a single Redis topic.
  ///
  /// Overflow does not affect durable storage. It is reported through the
  /// fan-out error handler and clients recover missed events through replay.
  final int maxPendingMessagesPerTopic;

  /// Whether the built-in reporter writes an unhandled final failure to stderr.
  ///
  /// Set this to false only when the host provides another operational signal,
  /// such as the `onFanoutError` callback supplied to [LiveServer.initialize].
  final bool reportUnhandledFailures;

  /// Returns the delay after failed attempt [attempt].
  Duration retryDelay(int attempt) =>
      Duration(microseconds: initialRetryDelay.inMicroseconds * (1 << attempt));
}
