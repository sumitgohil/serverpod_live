import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Authorizes a specific client command.
typedef LiveCommandAuthorization =
    Future<bool> Function(
      Session session,
      LiveCommandRequest request,
    );

/// Performs one trusted server-side command mutation.
typedef LiveCommandHandler =
    Future<LiveCommandResult> Function(
      Session session,
      LiveCommandRequest request,
      Transaction transaction,
    );

/// Result returned by a server command handler.
class LiveCommandResult {
  /// Creates an accepted command result.
  const LiveCommandResult.accepted({this.message, this.eventCursor})
    : accepted = true;

  /// Creates a rejected command result without executing an application mutation.
  const LiveCommandResult.rejected(this.message)
    : accepted = false,
      eventCursor = null;

  /// Whether the command mutation was accepted.
  final bool accepted;

  /// Optional caller-safe result message.
  final String? message;

  /// Cursor of a durable event emitted by the command, when applicable.
  final int? eventCursor;
}

class _LiveCommandDefinition {
  const _LiveCommandDefinition({
    required this.authorize,
    required this.handle,
  });

  final LiveCommandAuthorization authorize;
  final LiveCommandHandler handle;
}

/// Registry of server-owned client command handlers.
class LiveCommandRegistry {
  final Map<String, _LiveCommandDefinition> _definitions = {};

  /// Registers [commandType] exactly once for this live server instance.
  void register({
    required String commandType,
    required LiveCommandAuthorization authorize,
    required LiveCommandHandler handle,
  }) {
    if (commandType.isEmpty) {
      throw ArgumentError.value(
        commandType,
        'commandType',
        'Must not be empty.',
      );
    }
    if (_definitions.containsKey(commandType)) {
      throw StateError('A handler is already registered for "$commandType".');
    }
    _definitions[commandType] = _LiveCommandDefinition(
      authorize: authorize,
      handle: handle,
    );
  }

  /// Executes [request] once for the resolved actor and stores its receipt.
  Future<LiveCommandReceipt> execute(
    Session session,
    LiveCommandRequest request,
  ) async {
    final definition = _definitions[request.commandType];
    if (definition == null) {
      return LiveCommandReceipt(
        commandId: request.commandId,
        accepted: false,
        message: 'Unknown command type.',
      );
    }
    final actorKey = _actorKey(session, request);
    if (actorKey == null) {
      return LiveCommandReceipt(
        commandId: request.commandId,
        accepted: false,
        message: 'Anonymous commands require a participant id.',
      );
    }

    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      null,
      (transaction) async {
        final existing = await LiveCommandReceiptRecord.db.findFirstRow(
          session,
          where: (table) =>
              table.actorKey.equals(actorKey) &
              table.commandId.equals(request.commandId),
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );
        if (existing != null) return _receipt(existing);

        final authorized = await definition.authorize(session, request);
        final result = authorized
            ? await definition.handle(session, request, transaction)
            : const LiveCommandResult.rejected('Command access denied.');
        final record = await LiveCommandReceiptRecord.db.insertRow(
          session,
          LiveCommandReceiptRecord(
            actorKey: actorKey,
            commandId: request.commandId,
            accepted: result.accepted,
            message: result.message,
            eventCursor: result.eventCursor,
          ),
          transaction: transaction,
        );
        return _receipt(record);
      },
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.serializable,
      ),
    );
  }

  String? _actorKey(Session session, LiveCommandRequest request) {
    final user = session.authenticated;
    if (user != null) return 'user:${user.userIdentifier}';
    final participantId = request.anonymousParticipantId;
    if (participantId == null || participantId.isEmpty) return null;
    return 'anonymous:$participantId';
  }

  LiveCommandReceipt _receipt(LiveCommandReceiptRecord record) {
    return LiveCommandReceipt(
      commandId: record.commandId,
      accepted: record.accepted,
      message: record.message,
      eventCursor: record.eventCursor,
    );
  }
}
