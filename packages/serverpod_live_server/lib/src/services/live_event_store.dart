import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'live_retention.dart';

/// Persists and reads durable channel events.
class LiveEventStore {
  /// Appends a durable event while holding the channel cursor row lock.
  Future<LiveEvent> append(
    Session session, {
    required String channel,
    required String eventType,
    required String payloadJson,
    required Transaction transaction,
    required LiveRetention retention,
  }) async {
    var channelCursor = await LiveChannelCursor.db.findFirstRow(
      session,
      where: (table) => table.channel.equals(channel),
      transaction: transaction,
      lockMode: LockMode.forUpdate,
    );

    if (channelCursor == null) {
      channelCursor = await LiveChannelCursor.db.insertRow(
        session,
        LiveChannelCursor(channel: channel, cursor: 0),
        transaction: transaction,
      );
      await LiveChannelCursor.db.lockRows(
        session,
        where: (table) => table.id.equals(channelCursor!.id),
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
    }

    final nextCursor = channelCursor.cursor + 1;
    await LiveChannelCursor.db.updateRow(
      session,
      channelCursor.copyWith(cursor: nextCursor),
      transaction: transaction,
    );

    final record = await LiveDurableEvent.db.insertRow(
      session,
      LiveDurableEvent(
        channel: channel,
        cursor: nextCursor,
        eventType: eventType,
        payloadJson: payloadJson,
      ),
      transaction: transaction,
    );

    await _prune(
      session,
      channel: channel,
      newestCursor: nextCursor,
      retention: retention,
      transaction: transaction,
    );

    return LiveEvent(
      eventId: record.id!,
      channel: record.channel,
      cursor: record.cursor,
      eventType: record.eventType,
      payloadJson: record.payloadJson,
      createdAt: record.createdAt,
    );
  }

  /// Returns the latest committed cursor for [channel].
  Future<int> currentCursor(Session session, String channel) async {
    final cursor = await LiveChannelCursor.db.findFirstRow(
      session,
      where: (table) => table.channel.equals(channel),
    );
    return cursor?.cursor ?? 0;
  }

  /// Captures a cursor while holding its allocator row lock.
  Future<int> captureHighWaterCursor(
    Session session,
    String channel, {
    Transaction? transaction,
    bool ensureExists = false,
  }) {
    if (transaction != null) {
      return _lockedCursor(
        session,
        channel,
        transaction,
        ensureExists: ensureExists,
      );
    }
    return DatabaseUtil.runInTransactionOrSavepoint(
      session.db,
      null,
      (transaction) => _lockedCursor(
        session,
        channel,
        transaction,
        ensureExists: ensureExists,
      ),
    );
  }

  Future<int> _lockedCursor(
    Session session,
    String channel,
    Transaction transaction, {
    required bool ensureExists,
  }) async {
    var cursor = await LiveChannelCursor.db.findFirstRow(
      session,
      where: (table) => table.channel.equals(channel),
      transaction: transaction,
      lockMode: LockMode.forUpdate,
    );
    if (cursor == null && ensureExists) {
      cursor = await LiveChannelCursor.db.insertRow(
        session,
        LiveChannelCursor(channel: channel, cursor: 0),
        transaction: transaction,
      );
      await LiveChannelCursor.db.lockRows(
        session,
        where: (table) => table.id.equals(cursor!.id),
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
    }
    return cursor?.cursor ?? 0;
  }

  /// Returns retained events after [afterCursor], through [throughCursor].
  Future<List<LiveEvent>> replay(
    Session session, {
    required String channel,
    required int afterCursor,
    required int throughCursor,
  }) async {
    final earliest = await LiveDurableEvent.db.findFirstRow(
      session,
      where: (table) => table.channel.equals(channel),
      orderBy: (table) => table.cursor,
    );
    if (earliest != null && afterCursor < earliest.cursor - 1) {
      throw LiveResyncRequiredException(channel);
    }

    final records = await LiveDurableEvent.db.find(
      session,
      where: (table) =>
          table.channel.equals(channel) &
          (table.cursor > afterCursor) &
          (table.cursor <= throughCursor),
      orderBy: (table) => table.cursor,
    );
    return records
        .map(
          (record) => LiveEvent(
            eventId: record.id!,
            channel: record.channel,
            cursor: record.cursor,
            eventType: record.eventType,
            payloadJson: record.payloadJson,
            createdAt: record.createdAt,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _prune(
    Session session, {
    required String channel,
    required int newestCursor,
    required LiveRetention retention,
    required Transaction transaction,
  }) {
    final oldestCursor = newestCursor - retention.maxEventsPerChannel;
    return LiveDurableEvent.db.deleteWhere(
      session,
      where: (table) =>
          table.channel.equals(channel) & (table.cursor <= oldestCursor),
      transaction: transaction,
    );
  }
}

/// Indicates that retained history cannot satisfy a requested cursor.
class LiveResyncRequiredException implements Exception {
  /// Creates an exception for a channel that requires a fresh snapshot.
  const LiveResyncRequiredException(this.channel);

  /// The channel with expired history.
  final String channel;
}
