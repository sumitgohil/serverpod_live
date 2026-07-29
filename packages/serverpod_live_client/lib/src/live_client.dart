import 'package:serverpod_live_client/src/protocol/protocol.dart';

import 'live_channel.dart';
import 'live_event_codec.dart';

/// Entry point for typed, durable Serverpod Live channels.
class LiveClient {
  /// Creates a client from the generated module [caller].
  LiveClient(Caller caller) : _open = caller.live.subscribe;

  /// Creates a client with a custom transport, useful for tests and adapters.
  LiveClient.withOpener(LiveStreamOpener open) : _open = open;

  final LiveStreamOpener _open;

  /// Creates a typed channel. The caller owns its lifecycle.
  LiveChannel<T> channel<T>({
    required String name,
    required LiveEventCodec<T> codec,
    Duration Function(int attempt)? retryDelay,
  }) {
    return LiveChannel<T>(
      name: name,
      codec: codec,
      open: _open,
      retryDelay: retryDelay,
    );
  }
}
