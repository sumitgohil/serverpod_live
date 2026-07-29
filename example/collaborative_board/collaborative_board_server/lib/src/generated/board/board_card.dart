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

/// A persisted card in the public recovery demonstration board.
abstract class BoardCard
    implements _i1.TableRow<_i1.UuidValue?>, _i1.ProtocolSerialization {
  BoardCard._({
    this.id,
    required this.board,
    String? title,
    required this.position,
  }) : title = title ?? 'Untitled';

  factory BoardCard({
    _i1.UuidValue? id,
    required String board,
    String? title,
    required int position,
  }) = _BoardCardImpl;

  factory BoardCard.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoardCard(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      board: jsonSerialization['board'] as String,
      title: jsonSerialization['title'] as String?,
      position: jsonSerialization['position'] as int,
    );
  }

  static final t = BoardCardTable();

  static const db = BoardCardRepository._();

  @override
  _i1.UuidValue? id;

  String board;

  String title;

  int position;

  @override
  _i1.Table<_i1.UuidValue?> get table => t;

  /// Returns a shallow copy of this [BoardCard]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BoardCard copyWith({
    _i1.UuidValue? id,
    String? board,
    String? title,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoardCard',
      if (id != null) 'id': id?.toJson(),
      'board': board,
      'title': title,
      'position': position,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BoardCard',
      if (id != null) 'id': id?.toJson(),
      'board': board,
      'title': title,
      'position': position,
    };
  }

  static BoardCardInclude include() {
    return BoardCardInclude._();
  }

  static BoardCardIncludeList includeList({
    _i1.WhereExpressionBuilder<BoardCardTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BoardCardTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BoardCardTable>? orderByList,
    BoardCardInclude? include,
  }) {
    return BoardCardIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BoardCard.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(BoardCard.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BoardCardImpl extends BoardCard {
  _BoardCardImpl({
    _i1.UuidValue? id,
    required String board,
    String? title,
    required int position,
  }) : super._(
         id: id,
         board: board,
         title: title,
         position: position,
       );

  /// Returns a shallow copy of this [BoardCard]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BoardCard copyWith({
    Object? id = _Undefined,
    String? board,
    String? title,
    int? position,
  }) {
    return BoardCard(
      id: id is _i1.UuidValue? ? id : this.id,
      board: board ?? this.board,
      title: title ?? this.title,
      position: position ?? this.position,
    );
  }
}

class BoardCardUpdateTable extends _i1.UpdateTable<BoardCardTable> {
  BoardCardUpdateTable(super.table);

  _i1.ColumnValue<String, String> board(String value) => _i1.ColumnValue(
    table.board,
    value,
  );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<int, int> position(int value) => _i1.ColumnValue(
    table.position,
    value,
  );
}

class BoardCardTable extends _i1.Table<_i1.UuidValue?> {
  BoardCardTable({super.tableRelation}) : super(tableName: 'board_card') {
    updateTable = BoardCardUpdateTable(this);
    board = _i1.ColumnString(
      'board',
      this,
    );
    title = _i1.ColumnString(
      'title',
      this,
      hasDefault: true,
    );
    position = _i1.ColumnInt(
      'position',
      this,
    );
  }

  late final BoardCardUpdateTable updateTable;

  late final _i1.ColumnString board;

  late final _i1.ColumnString title;

  late final _i1.ColumnInt position;

  @override
  List<_i1.Column> get columns => [
    id,
    board,
    title,
    position,
  ];
}

class BoardCardInclude extends _i1.IncludeObject {
  BoardCardInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<_i1.UuidValue?> get table => BoardCard.t;
}

class BoardCardIncludeList extends _i1.IncludeList {
  BoardCardIncludeList._({
    _i1.WhereExpressionBuilder<BoardCardTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(BoardCard.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<_i1.UuidValue?> get table => BoardCard.t;
}

class BoardCardRepository {
  const BoardCardRepository._();

  /// Returns a list of [BoardCard]s matching the given query parameters.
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
  Future<List<BoardCard>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BoardCardTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BoardCardTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BoardCardTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<BoardCard>(
      where: where?.call(BoardCard.t),
      orderBy: orderBy?.call(BoardCard.t),
      orderByList: orderByList?.call(BoardCard.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [BoardCard] matching the given query parameters.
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
  Future<BoardCard?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BoardCardTable>? where,
    int? offset,
    _i1.OrderByBuilder<BoardCardTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BoardCardTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<BoardCard>(
      where: where?.call(BoardCard.t),
      orderBy: orderBy?.call(BoardCard.t),
      orderByList: orderByList?.call(BoardCard.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [BoardCard] by its [id] or null if no such row exists.
  Future<BoardCard?> findById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<BoardCard>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [BoardCard]s in the list and returns the inserted rows.
  ///
  /// The returned [BoardCard]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<BoardCard>> insert(
    _i1.DatabaseSession session,
    List<BoardCard> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<BoardCard>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [BoardCard] and returns the inserted row.
  ///
  /// The returned [BoardCard] will have its `id` field set.
  Future<BoardCard> insertRow(
    _i1.DatabaseSession session,
    BoardCard row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<BoardCard>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [BoardCard]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<BoardCard>> update(
    _i1.DatabaseSession session,
    List<BoardCard> rows, {
    _i1.ColumnSelections<BoardCardTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<BoardCard>(
      rows,
      columns: columns?.call(BoardCard.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BoardCard]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<BoardCard> updateRow(
    _i1.DatabaseSession session,
    BoardCard row, {
    _i1.ColumnSelections<BoardCardTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<BoardCard>(
      row,
      columns: columns?.call(BoardCard.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BoardCard] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<BoardCard?> updateById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    required _i1.ColumnValueListBuilder<BoardCardUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<BoardCard>(
      id,
      columnValues: columnValues(BoardCard.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [BoardCard]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<BoardCard>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<BoardCardUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<BoardCardTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BoardCardTable>? orderBy,
    _i1.OrderByListBuilder<BoardCardTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<BoardCard>(
      columnValues: columnValues(BoardCard.t.updateTable),
      where: where(BoardCard.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BoardCard.t),
      orderByList: orderByList?.call(BoardCard.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [BoardCard]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<BoardCard>> delete(
    _i1.DatabaseSession session,
    List<BoardCard> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<BoardCard>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [BoardCard].
  Future<BoardCard> deleteRow(
    _i1.DatabaseSession session,
    BoardCard row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<BoardCard>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<BoardCard>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BoardCardTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<BoardCard>(
      where: where(BoardCard.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BoardCardTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<BoardCard>(
      where: where?.call(BoardCard.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [BoardCard] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BoardCardTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<BoardCard>(
      where: where(BoardCard.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
