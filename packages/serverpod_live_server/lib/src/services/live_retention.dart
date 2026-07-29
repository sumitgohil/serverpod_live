/// Limits durable history retained for each channel.
class LiveRetention {
  /// Creates a retention policy that keeps the newest events in each channel.
  const LiveRetention({required this.maxEventsPerChannel})
    : assert(maxEventsPerChannel > 0);

  /// Maximum durable events retained for one channel.
  final int maxEventsPerChannel;
}
