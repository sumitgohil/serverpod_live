/// Connection state for a durable live channel.
enum LiveChannelStatus {
  /// Opening the initial stream.
  connecting,

  /// Receiving frames from an open stream.
  connected,

  /// Reopening a stream after a loss or cursor gap.
  recovering,

  /// Replay through the server's high-water cursor has completed.
  synchronized,

  /// The saved cursor is older than retained event history.
  resyncRequired,

  /// Explicitly paused by the application or its lifecycle integration.
  paused,

  /// A non-recoverable error occurred.
  failed,
}
