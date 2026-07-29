import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'board_service.dart';

/// Host endpoints for the persisted collaborative-board demonstration.
class BoardEndpoint extends Endpoint {
  final BoardService _service = BoardService();

  /// Loads an initial board snapshot and its durable channel cursor.
  Future<BoardSnapshot> load(Session session) => _service.load(session);

  /// Applies a server-trusted move and publishes its durable event.
  Future<void> moveCard(Session session) => _service.moveCard(session);

  /// Reloads a snapshot after the live channel requests a resync.
  Future<BoardSnapshot> refresh(Session session) => _service.load(session);
}
