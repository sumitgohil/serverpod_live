import 'dart:convert';
import 'dart:math';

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
    final payload = _payload(request);
    final title = _title(payload);
    if (title == null) {
      return const LiveCommandResult.rejected(
        'A card title between 1 and 120 characters is required.',
      );
    }
    final cards = await BoardCard.db.find(
      session,
      where: (table) => table.board.equals(demoChannel),
      transaction: transaction,
    );
    final created = BoardCard(
      id: UuidValue.fromString(Uuid().v7()),
      board: demoChannel,
      title: title,
      position: _nextPosition(cards),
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
    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  }

  Future<LiveCommandResult> _moveCard(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final id = _cardId(_payload(request));
    if (id == null) {
      return const LiveCommandResult.rejected('A valid card id is required.');
    }
    final card = await BoardCard.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (card == null) {
      return const LiveCommandResult.rejected('Card not found.');
    }
    final cards = await BoardCard.db.find(
      session,
      where: (table) => table.board.equals(demoChannel),
      transaction: transaction,
    );
    final position = _nextPosition(cards);
    final moved = card.copyWith(position: position);
    final event = await LiveServer.instance.publish(
      session,
      channel: cardsChannel,
      eventType: cardsEventType,
      payloadJson: _mutationJson('update', moved),
      mutate: (publishTransaction) => BoardCard.db.updateRow(
        session,
        moved,
        transaction: publishTransaction,
      ),
      transaction: transaction,
    );
    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  }

  Future<LiveCommandResult> _deleteCard(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final id = _cardId(_payload(request));
    if (id == null) {
      return const LiveCommandResult.rejected('A valid card id is required.');
    }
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
    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  }

  Map<String, dynamic>? _payload(LiveCommandRequest request) {
    try {
      final value = jsonDecode(request.payloadJson);
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  String? _title(Map<String, dynamic>? payload) {
    final value = payload?['title'];
    if (value is! String) return null;
    final title = value.trim();
    return title.isEmpty || title.length > 120 ? null : title;
  }

  UuidValue? _cardId(Map<String, dynamic>? payload) {
    final value = payload?['id'];
    if (value is! String) return null;
    try {
      return UuidValue.fromString(value);
    } on FormatException {
      return null;
    }
  }

  int _nextPosition(List<BoardCard> cards) =>
      cards.fold(-1, (position, card) => max(position, card.position)) + 1;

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
