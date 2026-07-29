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
import 'package:serverpod_client/serverpod_client.dart' as _i1;

/// A persisted task in the shared-team-todos demonstration.
abstract class TeamTodo implements _i1.SerializableModel {
  TeamTodo._({
    this.id,
    required this.team,
    required this.title,
    required this.assignee,
    required this.priority,
    bool? completed,
    required this.position,
  }) : completed = completed ?? false;

  factory TeamTodo({
    _i1.UuidValue? id,
    required String team,
    required String title,
    required String assignee,
    required int priority,
    bool? completed,
    required int position,
  }) = _TeamTodoImpl;

  factory TeamTodo.fromJson(Map<String, dynamic> jsonSerialization) {
    return TeamTodo(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      team: jsonSerialization['team'] as String,
      title: jsonSerialization['title'] as String,
      assignee: jsonSerialization['assignee'] as String,
      priority: jsonSerialization['priority'] as int,
      completed: jsonSerialization['completed'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['completed']),
      position: jsonSerialization['position'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _i1.UuidValue? id;

  String team;

  String title;

  String assignee;

  int priority;

  bool completed;

  int position;

  /// Returns a shallow copy of this [TeamTodo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TeamTodo copyWith({
    _i1.UuidValue? id,
    String? team,
    String? title,
    String? assignee,
    int? priority,
    bool? completed,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TeamTodo',
      if (id != null) 'id': id?.toJson(),
      'team': team,
      'title': title,
      'assignee': assignee,
      'priority': priority,
      'completed': completed,
      'position': position,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TeamTodoImpl extends TeamTodo {
  _TeamTodoImpl({
    _i1.UuidValue? id,
    required String team,
    required String title,
    required String assignee,
    required int priority,
    bool? completed,
    required int position,
  }) : super._(
         id: id,
         team: team,
         title: title,
         assignee: assignee,
         priority: priority,
         completed: completed,
         position: position,
       );

  /// Returns a shallow copy of this [TeamTodo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TeamTodo copyWith({
    Object? id = _Undefined,
    String? team,
    String? title,
    String? assignee,
    int? priority,
    bool? completed,
    int? position,
  }) {
    return TeamTodo(
      id: id is _i1.UuidValue? ? id : this.id,
      team: team ?? this.team,
      title: title ?? this.title,
      assignee: assignee ?? this.assignee,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
      position: position ?? this.position,
    );
  }
}
