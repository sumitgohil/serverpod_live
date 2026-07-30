/// Configures ephemeral local presence expiry.
class LivePresenceConfig {
  /// Creates presence timing configuration.
  const LivePresenceConfig({
    this.heartbeatInterval = const Duration(seconds: 10),
    this.expiry = const Duration(seconds: 30),
    this.remoteUpdateCoalesceWindow = const Duration(milliseconds: 50),
  });

  /// Suggested client heartbeat interval.
  final Duration heartbeatInterval;

  /// Server-authoritative inactivity expiry.
  final Duration expiry;

  /// Combines rapid remote updates for one participant into their latest state.
  ///
  /// Initial entries and departures are delivered immediately. Coalescing only
  /// applies to repeated remote updates, which prevents a busy Redis channel
  /// from repeatedly rebuilding every local subscriber's roster.
  final Duration remoteUpdateCoalesceWindow;
}
