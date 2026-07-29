import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'live_channel_lock.dart';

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
  const LiveCommandResult.accepted({
    this.message,
    this.eventCursor,
    this.events = const [],
  }) : accepted = true;

  /// Creates a rejected command result without executing an application mutation.
  const LiveCommandResult.rejected(this.message)
    : accepted = false,
      eventCursor = null,
      events = const [];

  /// Whether the command mutation was accepted.
  final bool accepted;

  /// Optional caller-safe result message.
  final String? message;

  /// Cursor of a durable event emitted by the command, when applicable.
  final int? eventCursor;

  /// Durable events to fan out only after the command transaction commits.
  final List<LiveEvent> events;
}

/// A committed command receipt together with events ready for local fan-out.
class LiveCommandExecution {
  const LiveCommandExecution({required this.receipt, required this.events});

  /// The persisted command receipt.
  final LiveCommandReceipt receipt;

  /// Events committed with the receipt. Duplicate command IDs have no events.
  final List<LiveEvent> events;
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
  final LiveChannelLock _receiptLock = LiveChannelLock();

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

  /// Executes [request] once and returns events only after its transaction commits.
  Future<LiveCommandExecution> execute(
    Session session,
    LiveCommandRequest request,
  ) async {
    final actorKey = _actorKey(session, request);
    if (actorKey == null) {
      return LiveCommandExecution(
        receipt: LiveCommandReceipt(
          commandId: request.commandId,
          accepted: false,
          message: 'Anonymous commands require a participant id.',
        ),
        events: const [],
      );
    }

    return _receiptLock.synchronized(
      'command:$actorKey:${request.commandId}',
      () => DatabaseUtil.runInTransactionOrSavepoint(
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
          if (existing != null) {
            return LiveCommandExecution(
              receipt: _receipt(existing),
              events: const [],
            );
          }

          final definition = _definitions[request.commandType];
          final result = definition == null
              ? const LiveCommandResult.rejected('Unknown command type.')
              : await _executeDefinition(
                  definition,
                  session,
                  request,
                  transaction,
                );
          if (!result.accepted && result.events.isNotEmpty) {
            throw StateError(
              'Rejected commands cannot publish durable events.',
            );
          }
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
          return LiveCommandExecution(
            receipt: _receipt(record),
            events: List.unmodifiable(result.events),
          );
        },
        settings: const TransactionSettings(
          isolationLevel: IsolationLevel.serializable,
        ),
      ),
    );
  }

  Future<LiveCommandResult> _executeDefinition(
    _LiveCommandDefinition definition,
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final authorized = await definition.authorize(session, request);
    return authorized
        ? definition.handle(session, request, transaction)
        : const LiveCommandResult.rejected('Command access denied.');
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
