/// Converts one client command to explicit JSON text.
class LiveCommandCodec<T> {
  /// Creates a codec for a registered server command.
  const LiveCommandCodec({required this.commandType, required this.encode});

  /// Registered server command name.
  final String commandType;

  /// Serializes the command payload to JSON text.
  final String Function(T command) encode;
}
