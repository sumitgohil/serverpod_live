import 'package:serverpod_live_client/src/protocol/protocol.dart';
import 'package:uuid/uuid.dart';

import 'live_channel.dart';
import 'live_collection.dart';
import 'live_command_codec.dart';
import 'live_command_failure.dart';
import 'live_event_codec.dart';

/// Entry point for typed, durable Serverpod Live channels.
class LiveClient {
  /// Creates a client from the generated module [caller].
  LiveClient(Caller caller)
    : _open = caller.live.subscribe,
      _command = caller.live.command;

  /// Creates a client with a custom transport, useful for tests and adapters.
  LiveClient.withOpener(LiveStreamOpener open, {CommandSender? command})
    : _open = open,
      _command = command;

  final LiveStreamOpener _open;
  final CommandSender? _command;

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

  /// Creates an ordered collection maintained from a snapshot and mutations.
  LiveCollection<T> collection<T>({
    required String channel,
    required LiveCollectionCodec<T> codec,
    required Future<LiveCollectionSnapshot<T>> Function() loadSnapshot,
    required String Function(T item) itemId,
    int Function(T left, T right)? compare,
  }) {
    return LiveCollection<T>(
      channel: this.channel(name: channel, codec: codec),
      loadSnapshot: loadSnapshot,
      itemId: itemId,
      compare: compare,
    );
  }

  /// Sends a typed command to its trusted server handler.
  Future<LiveCommandReceipt> command<T>({
    required String channel,
    required LiveCommandCodec<T> codec,
    required T command,
    String? anonymousParticipantId,
    UuidValue? commandId,
  }) async {
    final sender = _command;
    if (sender == null) {
      throw StateError(
        'This LiveClient was created without command transport.',
      );
    }
    final receipt = await sender(
      LiveCommandRequest(
        commandId: commandId ?? UuidValue.fromString(Uuid().v7()),
        commandType: codec.commandType,
        channel: channel,
        payloadJson: codec.encode(command),
        anonymousParticipantId: anonymousParticipantId,
      ),
    );
    if (!receipt.accepted) {
      throw LiveCommandFailure(receipt.message ?? 'Command rejected.');
    }
    return receipt;
  }
}

/// Sends a generated command request over the Serverpod transport.
typedef CommandSender =
    Future<LiveCommandReceipt> Function(
      LiveCommandRequest request,
    );
