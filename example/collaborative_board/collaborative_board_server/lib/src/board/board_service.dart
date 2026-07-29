import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../generated/protocol.dart';

/// Owns board queries and trusted command handlers for the demonstration.
class BoardService {
  /// Public board channel used by the local example.
  static const demoChannel = 'board:demo';

  /// Durable collection channel carrying card mutations.
  static const cardsChannel = 'board:demo:cards';

  /// Event type consumed by the board collection codec.
  static const cardsEventType = 'board.cards';

  /// Registers board commands before the server starts.
  void registerCommands(LiveServer live) {
    live.commands
      ..register(
        commandType: 'board.addCard',
        authorize: _authorize,
        handle: _addCard,
      )
      ..register(
        commandType: 'board.moveCard',
        authorize: _authorize,
        handle: _moveCard,
      )
      ..register(
        commandType: 'board.deleteCard',
        authorize: _authorize,
        handle: _deleteCard,
      );
  }

  /// Loads all cards with the cursor represented by the snapshot.
  Future<BoardSnapshot> load(Session session) async {
    final snapshot = await LiveServer.instance.snapshot(
      session,
      channel: cardsChannel,
      read: (transaction) => BoardCard.db.find(
        session,
        where: (table) => table.board.equals(demoChannel),
        orderBy: (table) => table.position,
        transaction: transaction,
      ),
    );
    return BoardSnapshot(cards: snapshot.value, cursor: snapshot.cursor);
  }

  Future<bool> _authorize(Session session, LiveCommandRequest request) async =>
      request.channel == demoChannel;

  Future<LiveCommandResult> _addCard(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final title =
        (jsonDecode(request.payloadJson) as Map<String, dynamic>)['title']
            as String;
    final count = await BoardCard.db.count(
      session,
      where: (table) => table.board.equals(demoChannel),
      transaction: transaction,
    );
    final created = BoardCard(
      id: UuidValue.fromString(Uuid().v7()),
      board: demoChannel,
      title: title,
      position: count,
    );
    final event = await LiveServer.instance.publish(
      session,
      channel: cardsChannel,
      eventType: cardsEventType,
      payloadJson: _mutationJson('insert', created),
      mutate: (publishTransaction) => BoardCard.db.insertRow(
        session,
        created,
        transaction: publishTransaction,
      ),
      transaction: transaction,
    );
    return LiveCommandResult.accepted(eventCursor: event.cursor);
  }

  Future<LiveCommandResult> _moveCard(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final json = jsonDecode(request.payloadJson) as Map<String, dynamic>;
    final id = UuidValue.fromString(json['id'] as String);
    final card = await BoardCard.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (card == null) {
      return const LiveCommandResult.rejected('Card not found.');
    }
    final position = json['position'] as int;
    final event = await LiveServer.instance.publish(
      session,
      channel: cardsChannel,
      eventType: cardsEventType,
      payloadJson: _mutationJson('update', card.copyWith(position: position)),
      mutate: (publishTransaction) => BoardCard.db.updateRow(
        session,
        card.copyWith(position: position),
        transaction: publishTransaction,
      ),
      transaction: transaction,
    );
    return LiveCommandResult.accepted(eventCursor: event.cursor);
  }

  Future<LiveCommandResult> _deleteCard(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final id = UuidValue.fromString(
      (jsonDecode(request.payloadJson) as Map<String, dynamic>)['id'] as String,
    );
    final card = await BoardCard.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (card == null) {
      return const LiveCommandResult.rejected('Card not found.');
    }
    final event = await LiveServer.instance.publish(
      session,
      channel: cardsChannel,
      eventType: cardsEventType,
      payloadJson: jsonEncode({'kind': 'remove', 'itemId': id.toString()}),
      mutate: (publishTransaction) => BoardCard.db.deleteRow(
        session,
        card,
        transaction: publishTransaction,
      ),
      transaction: transaction,
    );
    return LiveCommandResult.accepted(eventCursor: event.cursor);
  }

  String _mutationJson(String kind, BoardCard card) => jsonEncode({
    'kind': kind,
    'itemId': card.id.toString(),
    'item': {
      'id': card.id.toString(),
      'board': card.board,
      'title': card.title,
      'position': card.position,
    },
  });
}
