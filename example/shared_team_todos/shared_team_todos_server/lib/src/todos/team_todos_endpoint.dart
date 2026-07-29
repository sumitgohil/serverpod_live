import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'team_todos_service.dart';

/// Host endpoints for the shared, durable team-todo example.
class TeamTodosEndpoint extends Endpoint {
  final TeamTodosService _service = TeamTodosService();

  /// Loads an initial task snapshot with its collection cursor.
  Future<TeamTodoSnapshot> load(Session session) => _service.load(session);

  /// Reloads the task snapshot after a retained-history resync request.
  Future<TeamTodoSnapshot> refresh(Session session) => _service.load(session);
}
