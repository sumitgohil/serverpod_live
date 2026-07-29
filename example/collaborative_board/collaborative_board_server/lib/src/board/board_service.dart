import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../generated/protocol.dart';

/// Keeps board persistence and durable-event publication together.
class BoardService {
  /// The intentionally public channel used by this local demonstration.
  static const demoChannel = 'board:demo';

  /// Loads the card state and cursor used to start a subscription.
  Future<BoardSnapshot> load(Session session) async {
    final card = await _card(session);
    final cursor = await LiveServer.instance.currentCursor(
      session,
      demoChannel,
    );
    return BoardSnapshot(card: card, cursor: cursor);
  }

  /// Moves the card and appends its durable event in one transaction.
  Future<void> moveCard(Session session) async {
    final card = await _card(session);
    final moved = CardMoved(cardId: card.id!, position: card.position + 1);
    await LiveServer.instance.publish(
      session,
      channel: demoChannel,
      eventType: cardMovedEventType,
      payloadJson: jsonEncode({
        'cardId': moved.cardId.toString(),
        'position': moved.position,
      }),
      mutate: (transaction) => BoardCard.db.updateRow(
        session,
        card.copyWith(position: moved.position),
        transaction: transaction,
      ),
    );
  }

  static const cardMovedEventType = 'board.cardMoved';

  Future<BoardCard> _card(Session session) async {
    final existing = await BoardCard.db.findFirstRow(
      session,
      where: (table) => table.board.equals(demoChannel),
    );
    if (existing != null) return existing;
    return BoardCard.db.insertRow(
      session,
      BoardCard(board: demoChannel, position: 0),
    );
  }
}
