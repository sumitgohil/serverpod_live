/// Indicates that a trusted server command was rejected.
class LiveCommandFailure implements Exception {
  /// Creates a command failure with a caller-safe message.
  const LiveCommandFailure(this.message);

  /// Explanation supplied by the server.
  final String message;

  @override
  String toString() => 'LiveCommandFailure: $message';
}
