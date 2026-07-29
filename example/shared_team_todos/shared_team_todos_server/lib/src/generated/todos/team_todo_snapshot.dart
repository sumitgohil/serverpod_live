/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import '../todos/team_todo.dart' as _i2;
import 'package:shared_team_todos_server/src/generated/protocol.dart' as _i3;

/// A consistent task-list snapshot paired with its durable collection cursor.
abstract class TeamTodoSnapshot
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TeamTodoSnapshot._({
    required this.todos,
    required this.cursor,
  });

  factory TeamTodoSnapshot({
    required List<_i2.TeamTodo> todos,
    required int cursor,
  }) = _TeamTodoSnapshotImpl;

  factory TeamTodoSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return TeamTodoSnapshot(
      todos: _i3.Protocol().deserialize<List<_i2.TeamTodo>>(
        jsonSerialization['todos'],
      ),
      cursor: jsonSerialization['cursor'] as int,
    );
  }

  List<_i2.TeamTodo> todos;

  int cursor;

  /// Returns a shallow copy of this [TeamTodoSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TeamTodoSnapshot copyWith({
    List<_i2.TeamTodo>? todos,
    int? cursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TeamTodoSnapshot',
      'todos': todos.toJson(valueToJson: (v) => v.toJson()),
      'cursor': cursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TeamTodoSnapshot',
      'todos': todos.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'cursor': cursor,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TeamTodoSnapshotImpl extends TeamTodoSnapshot {
  _TeamTodoSnapshotImpl({
    required List<_i2.TeamTodo> todos,
    required int cursor,
  }) : super._(
         todos: todos,
         cursor: cursor,
       );

  /// Returns a shallow copy of this [TeamTodoSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TeamTodoSnapshot copyWith({
    List<_i2.TeamTodo>? todos,
    int? cursor,
  }) {
    return TeamTodoSnapshot(
      todos: todos ?? this.todos.map((e0) => e0.copyWith()).toList(),
      cursor: cursor ?? this.cursor,
    );
  }
}
