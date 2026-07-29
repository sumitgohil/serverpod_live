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

/// Persisted cursor allocator for one durable channel.
abstract class LiveChannelCursor
    implements _i1.TableRow<_i1.UuidValue?>, _i1.ProtocolSerialization {
  LiveChannelCursor._({
    this.id,
    required this.channel,
    required this.cursor,
  });

  factory LiveChannelCursor({
    _i1.UuidValue? id,
    required String channel,
    required int cursor,
  }) = _LiveChannelCursorImpl;

  factory LiveChannelCursor.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveChannelCursor(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      channel: jsonSerialization['channel'] as String,
      cursor: jsonSerialization['cursor'] as int,
    );
  }

  static final t = LiveChannelCursorTable();

  static const db = LiveChannelCursorRepository._();

  @override
  _i1.UuidValue? id;

  String channel;

  int cursor;

  @override
  _i1.Table<_i1.UuidValue?> get table => t;

  /// Returns a shallow copy of this [LiveChannelCursor]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveChannelCursor copyWith({
    _i1.UuidValue? id,
    String? channel,
    int? cursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveChannelCursor',
      if (id != null) 'id': id?.toJson(),
      'channel': channel,
      'cursor': cursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveChannelCursor',
      if (id != null) 'id': id?.toJson(),
      'channel': channel,
      'cursor': cursor,
    };
  }

  static LiveChannelCursorInclude include() {
    return LiveChannelCursorInclude._();
  }

  static LiveChannelCursorIncludeList includeList({
    _i1.WhereExpressionBuilder<LiveChannelCursorTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveChannelCursorTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveChannelCursorTable>? orderByList,
    LiveChannelCursorInclude? include,
  }) {
    return LiveChannelCursorIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveChannelCursor.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(LiveChannelCursor.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveChannelCursorImpl extends LiveChannelCursor {
  _LiveChannelCursorImpl({
    _i1.UuidValue? id,
    required String channel,
    required int cursor,
  }) : super._(
         id: id,
         channel: channel,
         cursor: cursor,
       );

  /// Returns a shallow copy of this [LiveChannelCursor]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveChannelCursor copyWith({
    Object? id = _Undefined,
    String? channel,
    int? cursor,
  }) {
    return LiveChannelCursor(
      id: id is _i1.UuidValue? ? id : this.id,
      channel: channel ?? this.channel,
      cursor: cursor ?? this.cursor,
    );
  }
}

class LiveChannelCursorUpdateTable
    extends _i1.UpdateTable<LiveChannelCursorTable> {
  LiveChannelCursorUpdateTable(super.table);

  _i1.ColumnValue<String, String> channel(String value) => _i1.ColumnValue(
    table.channel,
    value,
  );

  _i1.ColumnValue<int, int> cursor(int value) => _i1.ColumnValue(
    table.cursor,
    value,
  );
}

class LiveChannelCursorTable extends _i1.Table<_i1.UuidValue?> {
  LiveChannelCursorTable({super.tableRelation})
    : super(tableName: 'serverpod_live_channel_cursor') {
    updateTable = LiveChannelCursorUpdateTable(this);
    channel = _i1.ColumnString(
      'channel',
      this,
    );
    cursor = _i1.ColumnInt(
      'cursor',
      this,
    );
  }

  late final LiveChannelCursorUpdateTable updateTable;

  late final _i1.ColumnString channel;

  late final _i1.ColumnInt cursor;

  @override
  List<_i1.Column> get columns => [
    id,
    channel,
    cursor,
  ];
}

class LiveChannelCursorInclude extends _i1.IncludeObject {
  LiveChannelCursorInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<_i1.UuidValue?> get table => LiveChannelCursor.t;
}

class LiveChannelCursorIncludeList extends _i1.IncludeList {
  LiveChannelCursorIncludeList._({
    _i1.WhereExpressionBuilder<LiveChannelCursorTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LiveChannelCursor.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<_i1.UuidValue?> get table => LiveChannelCursor.t;
}

class LiveChannelCursorRepository {
  const LiveChannelCursorRepository._();

  /// Returns a list of [LiveChannelCursor]s matching the given query parameters.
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
  Future<List<LiveChannelCursor>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveChannelCursorTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveChannelCursorTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveChannelCursorTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LiveChannelCursor>(
      where: where?.call(LiveChannelCursor.t),
      orderBy: orderBy?.call(LiveChannelCursor.t),
      orderByList: orderByList?.call(LiveChannelCursor.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [LiveChannelCursor] matching the given query parameters.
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
  Future<LiveChannelCursor?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveChannelCursorTable>? where,
    int? offset,
    _i1.OrderByBuilder<LiveChannelCursorTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveChannelCursorTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LiveChannelCursor>(
      where: where?.call(LiveChannelCursor.t),
      orderBy: orderBy?.call(LiveChannelCursor.t),
      orderByList: orderByList?.call(LiveChannelCursor.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LiveChannelCursor] by its [id] or null if no such row exists.
  Future<LiveChannelCursor?> findById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LiveChannelCursor>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LiveChannelCursor]s in the list and returns the inserted rows.
  ///
  /// The returned [LiveChannelCursor]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<LiveChannelCursor>> insert(
    _i1.DatabaseSession session,
    List<LiveChannelCursor> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<LiveChannelCursor>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [LiveChannelCursor] and returns the inserted row.
  ///
  /// The returned [LiveChannelCursor] will have its `id` field set.
  Future<LiveChannelCursor> insertRow(
    _i1.DatabaseSession session,
    LiveChannelCursor row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<LiveChannelCursor>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [LiveChannelCursor]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<LiveChannelCursor>> update(
    _i1.DatabaseSession session,
    List<LiveChannelCursor> rows, {
    _i1.ColumnSelections<LiveChannelCursorTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<LiveChannelCursor>(
      rows,
      columns: columns?.call(LiveChannelCursor.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveChannelCursor]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LiveChannelCursor> updateRow(
    _i1.DatabaseSession session,
    LiveChannelCursor row, {
    _i1.ColumnSelections<LiveChannelCursorTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<LiveChannelCursor>(
      row,
      columns: columns?.call(LiveChannelCursor.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveChannelCursor] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LiveChannelCursor?> updateById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    required _i1.ColumnValueListBuilder<LiveChannelCursorUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<LiveChannelCursor>(
      id,
      columnValues: columnValues(LiveChannelCursor.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LiveChannelCursor]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<LiveChannelCursor>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<LiveChannelCursorUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<LiveChannelCursorTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveChannelCursorTable>? orderBy,
    _i1.OrderByListBuilder<LiveChannelCursorTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<LiveChannelCursor>(
      columnValues: columnValues(LiveChannelCursor.t.updateTable),
      where: where(LiveChannelCursor.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveChannelCursor.t),
      orderByList: orderByList?.call(LiveChannelCursor.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [LiveChannelCursor]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<LiveChannelCursor>> delete(
    _i1.DatabaseSession session,
    List<LiveChannelCursor> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<LiveChannelCursor>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [LiveChannelCursor].
  Future<LiveChannelCursor> deleteRow(
    _i1.DatabaseSession session,
    LiveChannelCursor row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LiveChannelCursor>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<LiveChannelCursor>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LiveChannelCursorTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<LiveChannelCursor>(
      where: where(LiveChannelCursor.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveChannelCursorTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<LiveChannelCursor>(
      where: where?.call(LiveChannelCursor.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LiveChannelCursor] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LiveChannelCursorTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LiveChannelCursor>(
      where: where(LiveChannelCursor.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
