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

/// A persisted task in the shared-team-todos demonstration.
abstract class TeamTodo
    implements _i1.TableRow<_i1.UuidValue?>, _i1.ProtocolSerialization {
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

  static final t = TeamTodoTable();

  static const db = TeamTodoRepository._();

  @override
  _i1.UuidValue? id;

  String team;

  String title;

  String assignee;

  int priority;

  bool completed;

  int position;

  @override
  _i1.Table<_i1.UuidValue?> get table => t;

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
  Map<String, dynamic> toJsonForProtocol() {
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

  static TeamTodoInclude include() {
    return TeamTodoInclude._();
  }

  static TeamTodoIncludeList includeList({
    _i1.WhereExpressionBuilder<TeamTodoTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TeamTodoTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TeamTodoTable>? orderByList,
    TeamTodoInclude? include,
  }) {
    return TeamTodoIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TeamTodo.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(TeamTodo.t),
      include: include,
    );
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

class TeamTodoUpdateTable extends _i1.UpdateTable<TeamTodoTable> {
  TeamTodoUpdateTable(super.table);

  _i1.ColumnValue<String, String> team(String value) => _i1.ColumnValue(
    table.team,
    value,
  );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<String, String> assignee(String value) => _i1.ColumnValue(
    table.assignee,
    value,
  );

  _i1.ColumnValue<int, int> priority(int value) => _i1.ColumnValue(
    table.priority,
    value,
  );

  _i1.ColumnValue<bool, bool> completed(bool value) => _i1.ColumnValue(
    table.completed,
    value,
  );

  _i1.ColumnValue<int, int> position(int value) => _i1.ColumnValue(
    table.position,
    value,
  );
}

class TeamTodoTable extends _i1.Table<_i1.UuidValue?> {
  TeamTodoTable({super.tableRelation}) : super(tableName: 'team_todo') {
    updateTable = TeamTodoUpdateTable(this);
    team = _i1.ColumnString(
      'team',
      this,
    );
    title = _i1.ColumnString(
      'title',
      this,
    );
    assignee = _i1.ColumnString(
      'assignee',
      this,
    );
    priority = _i1.ColumnInt(
      'priority',
      this,
    );
    completed = _i1.ColumnBool(
      'completed',
      this,
      hasDefault: true,
    );
    position = _i1.ColumnInt(
      'position',
      this,
    );
  }

  late final TeamTodoUpdateTable updateTable;

  late final _i1.ColumnString team;

  late final _i1.ColumnString title;

  late final _i1.ColumnString assignee;

  late final _i1.ColumnInt priority;

  late final _i1.ColumnBool completed;

  late final _i1.ColumnInt position;

  @override
  List<_i1.Column> get columns => [
    id,
    team,
    title,
    assignee,
    priority,
    completed,
    position,
  ];
}

class TeamTodoInclude extends _i1.IncludeObject {
  TeamTodoInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<_i1.UuidValue?> get table => TeamTodo.t;
}

class TeamTodoIncludeList extends _i1.IncludeList {
  TeamTodoIncludeList._({
    _i1.WhereExpressionBuilder<TeamTodoTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TeamTodo.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<_i1.UuidValue?> get table => TeamTodo.t;
}

class TeamTodoRepository {
  const TeamTodoRepository._();

  /// Returns a list of [TeamTodo]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<TeamTodo>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TeamTodoTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TeamTodoTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TeamTodoTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TeamTodo>(
      where: where?.call(TeamTodo.t),
      orderBy: orderBy?.call(TeamTodo.t),
      orderByList: orderByList?.call(TeamTodo.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [TeamTodo] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<TeamTodo?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TeamTodoTable>? where,
    int? offset,
    _i1.OrderByBuilder<TeamTodoTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TeamTodoTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TeamTodo>(
      where: where?.call(TeamTodo.t),
      orderBy: orderBy?.call(TeamTodo.t),
      orderByList: orderByList?.call(TeamTodo.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TeamTodo] by its [id] or null if no such row exists.
  Future<TeamTodo?> findById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TeamTodo>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TeamTodo]s in the list and returns the inserted rows.
  ///
  /// The returned [TeamTodo]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<TeamTodo>> insert(
    _i1.DatabaseSession session,
    List<TeamTodo> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<TeamTodo>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [TeamTodo] and returns the inserted row.
  ///
  /// The returned [TeamTodo] will have its `id` field set.
  Future<TeamTodo> insertRow(
    _i1.DatabaseSession session,
    TeamTodo row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<TeamTodo>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [TeamTodo]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<TeamTodo>> update(
    _i1.DatabaseSession session,
    List<TeamTodo> rows, {
    _i1.ColumnSelections<TeamTodoTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<TeamTodo>(
      rows,
      columns: columns?.call(TeamTodo.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TeamTodo]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TeamTodo> updateRow(
    _i1.DatabaseSession session,
    TeamTodo row, {
    _i1.ColumnSelections<TeamTodoTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<TeamTodo>(
      row,
      columns: columns?.call(TeamTodo.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TeamTodo] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TeamTodo?> updateById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    required _i1.ColumnValueListBuilder<TeamTodoUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<TeamTodo>(
      id,
      columnValues: columnValues(TeamTodo.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TeamTodo]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<TeamTodo>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<TeamTodoUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<TeamTodoTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TeamTodoTable>? orderBy,
    _i1.OrderByListBuilder<TeamTodoTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<TeamTodo>(
      columnValues: columnValues(TeamTodo.t.updateTable),
      where: where(TeamTodo.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TeamTodo.t),
      orderByList: orderByList?.call(TeamTodo.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [TeamTodo]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<TeamTodo>> delete(
    _i1.DatabaseSession session,
    List<TeamTodo> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<TeamTodo>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [TeamTodo].
  Future<TeamTodo> deleteRow(
    _i1.DatabaseSession session,
    TeamTodo row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TeamTodo>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<TeamTodo>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<TeamTodoTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<TeamTodo>(
      where: where(TeamTodo.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TeamTodoTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<TeamTodo>(
      where: where?.call(TeamTodo.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TeamTodo] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<TeamTodoTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TeamTodo>(
      where: where(TeamTodo.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
