/// Configures ephemeral local presence expiry.
class LivePresenceConfig {
  /// Creates presence timing configuration.
  const LivePresenceConfig({
    this.heartbeatInterval = const Duration(seconds: 10),
    this.expiry = const Duration(seconds: 30),
  });

  /// Suggested client heartbeat interval.
  final Duration heartbeatInterval;

  /// Server-authoritative inactivity expiry.
  final Duration expiry;
}
