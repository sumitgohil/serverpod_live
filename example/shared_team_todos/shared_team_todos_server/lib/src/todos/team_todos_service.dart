import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../generated/protocol.dart';

/// Owns durable task mutations and server-authoritative command handlers.
class TeamTodosService {
  /// Public channel used for commands and ephemeral team presence.
  static const teamChannel = 'team:demo';

  /// Durable collection channel carrying ordered task mutations.
  static const todosChannel = 'team:demo:todos';

  /// Event type decoded by the client collection codec.
  static const todosEventType = 'team.todos';

  /// Registers all commands before the Serverpod starts accepting requests.
  void registerCommands(LiveServer live) {
    live.commands
      ..register(
        commandType: 'team.addTodo',
        authorize: _authorize,
        handle: _addTodo,
      )
      ..register(
        commandType: 'team.toggleTodo',
        authorize: _authorize,
        handle: _toggleTodo,
      )
      ..register(
        commandType: 'team.assignTodo',
        authorize: _authorize,
        handle: _assignTodo,
      )
      ..register(
        commandType: 'team.deleteTodo',
        authorize: _authorize,
        handle: _deleteTodo,
      );
  }

  /// Reads tasks while the collection cursor is protected from mutations.
  Future<TeamTodoSnapshot> load(Session session) async {
    final snapshot = await LiveServer.instance.snapshot(
      session,
      channel: todosChannel,
      read: (transaction) => TeamTodo.db.find(
        session,
        where: (table) => table.team.equals(teamChannel),
        orderBy: (table) => table.position,
        transaction: transaction,
      ),
    );
    return TeamTodoSnapshot(todos: snapshot.value, cursor: snapshot.cursor);
  }

  Future<bool> _authorize(Session session, LiveCommandRequest request) async =>
      request.channel == teamChannel;

  Future<LiveCommandResult> _addTodo(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final payload = _payload(request);
    final title = _text(payload, 'title', maximumLength: 120);
    final assignee = _text(payload, 'assignee', maximumLength: 40);
    final priority = payload?['priority'];
    if (title == null ||
        assignee == null ||
        priority is! int ||
        priority < 1 ||
        priority > 3) {
      return const LiveCommandResult.rejected(
        'A title, assignee, and priority from 1 to 3 are required.',
      );
    }
    final todos = await _teamTodos(session, transaction);
    final created = TeamTodo(
      id: UuidValue.fromString(Uuid().v7()),
      team: teamChannel,
      title: title,
      assignee: assignee,
      priority: priority,
      position: _nextPosition(todos),
    );
    return _upsert(
      session,
      transaction,
      kind: 'insert',
      todo: created,
      write: (publishTransaction) => TeamTodo.db.insertRow(
        session,
        created,
        transaction: publishTransaction,
      ),
    );
  }

  Future<LiveCommandResult> _toggleTodo(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final todo = await _todoByRequest(session, request, transaction);
    if (todo == null) {
      return const LiveCommandResult.rejected('Task not found.');
    }
    final completed = _payload(request)?['completed'];
    if (completed is! bool) {
      return const LiveCommandResult.rejected('A completed value is required.');
    }
    final changed = todo.copyWith(completed: completed);
    return _upsert(
      session,
      transaction,
      kind: 'update',
      todo: changed,
      write: (publishTransaction) => TeamTodo.db.updateRow(
        session,
        changed,
        transaction: publishTransaction,
      ),
    );
  }

  Future<LiveCommandResult> _assignTodo(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final todo = await _todoByRequest(session, request, transaction);
    if (todo == null) {
      return const LiveCommandResult.rejected('Task not found.');
    }
    final assignee = _text(_payload(request), 'assignee', maximumLength: 40);
    if (assignee == null) {
      return const LiveCommandResult.rejected('A valid assignee is required.');
    }
    final changed = todo.copyWith(assignee: assignee);
    return _upsert(
      session,
      transaction,
      kind: 'update',
      todo: changed,
      write: (publishTransaction) => TeamTodo.db.updateRow(
        session,
        changed,
        transaction: publishTransaction,
      ),
    );
  }

  Future<LiveCommandResult> _deleteTodo(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final todo = await _todoByRequest(session, request, transaction);
    if (todo == null) {
      return const LiveCommandResult.rejected('Task not found.');
    }
    final event = await LiveServer.instance.publish(
      session,
      channel: todosChannel,
      eventType: todosEventType,
      payloadJson: jsonEncode({'kind': 'remove', 'itemId': todo.id.toString()}),
      mutate: (publishTransaction) => TeamTodo.db.deleteRow(
        session,
        todo,
        transaction: publishTransaction,
      ),
      transaction: transaction,
    );
    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  }

  Future<LiveCommandResult> _upsert(
    Session session,
    Transaction transaction, {
    required String kind,
    required TeamTodo todo,
    required Future<void> Function(Transaction) write,
  }) async {
    final event = await LiveServer.instance.publish(
      session,
      channel: todosChannel,
      eventType: todosEventType,
      payloadJson: _mutationJson(kind, todo),
      mutate: write,
      transaction: transaction,
    );
    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  }

  Future<TeamTodo?> _todoByRequest(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final rawId = _payload(request)?['id'];
    if (rawId is! String) return null;
    try {
      return TeamTodo.db.findById(
        session,
        UuidValue.fromString(rawId),
        transaction: transaction,
      );
    } on FormatException {
      return null;
    }
  }

  Future<List<TeamTodo>> _teamTodos(
    Session session,
    Transaction transaction,
  ) => TeamTodo.db.find(
    session,
    where: (table) => table.team.equals(teamChannel),
    transaction: transaction,
  );

  Map<String, dynamic>? _payload(LiveCommandRequest request) {
    try {
      final value = jsonDecode(request.payloadJson);
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  String? _text(
    Map<String, dynamic>? payload,
    String key, {
    required int maximumLength,
  }) {
    final value = payload?[key];
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty || text.length > maximumLength ? null : text;
  }

  int _nextPosition(List<TeamTodo> todos) =>
      todos.fold(-1, (position, todo) => max(position, todo.position)) + 1;

  String _mutationJson(String kind, TeamTodo todo) => jsonEncode({
    'kind': kind,
    'itemId': todo.id.toString(),
    'item': {
      'id': todo.id.toString(),
      'team': todo.team,
      'title': todo.title,
      'assignee': todo.assignee,
      'priority': todo.priority,
      'completed': todo.completed,
      'position': todo.position,
    },
  });
}
