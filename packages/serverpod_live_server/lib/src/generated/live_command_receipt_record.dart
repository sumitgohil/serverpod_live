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

/// Internal idempotency record for a client command.
abstract class LiveCommandReceiptRecord
    implements _i1.TableRow<_i1.UuidValue?>, _i1.ProtocolSerialization {
  LiveCommandReceiptRecord._({
    this.id,
    required this.actorKey,
    required this.commandId,
    required this.accepted,
    this.message,
    this.eventCursor,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory LiveCommandReceiptRecord({
    _i1.UuidValue? id,
    required String actorKey,
    required _i1.UuidValue commandId,
    required bool accepted,
    String? message,
    int? eventCursor,
    DateTime? createdAt,
  }) = _LiveCommandReceiptRecordImpl;

  factory LiveCommandReceiptRecord.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return LiveCommandReceiptRecord(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      actorKey: jsonSerialization['actorKey'] as String,
      commandId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['commandId'],
      ),
      accepted: _i1.BoolJsonExtension.fromJson(jsonSerialization['accepted']),
      message: jsonSerialization['message'] as String?,
      eventCursor: jsonSerialization['eventCursor'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = LiveCommandReceiptRecordTable();

  static const db = LiveCommandReceiptRecordRepository._();

  @override
  _i1.UuidValue? id;

  String actorKey;

  _i1.UuidValue commandId;

  bool accepted;

  String? message;

  int? eventCursor;

  DateTime createdAt;

  @override
  _i1.Table<_i1.UuidValue?> get table => t;

  /// Returns a shallow copy of this [LiveCommandReceiptRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveCommandReceiptRecord copyWith({
    _i1.UuidValue? id,
    String? actorKey,
    _i1.UuidValue? commandId,
    bool? accepted,
    String? message,
    int? eventCursor,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveCommandReceiptRecord',
      if (id != null) 'id': id?.toJson(),
      'actorKey': actorKey,
      'commandId': commandId.toJson(),
      'accepted': accepted,
      if (message != null) 'message': message,
      if (eventCursor != null) 'eventCursor': eventCursor,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveCommandReceiptRecord',
      if (id != null) 'id': id?.toJson(),
      'actorKey': actorKey,
      'commandId': commandId.toJson(),
      'accepted': accepted,
      if (message != null) 'message': message,
      if (eventCursor != null) 'eventCursor': eventCursor,
      'createdAt': createdAt.toJson(),
    };
  }

  static LiveCommandReceiptRecordInclude include() {
    return LiveCommandReceiptRecordInclude._();
  }

  static LiveCommandReceiptRecordIncludeList includeList({
    _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveCommandReceiptRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveCommandReceiptRecordTable>? orderByList,
    LiveCommandReceiptRecordInclude? include,
  }) {
    return LiveCommandReceiptRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveCommandReceiptRecord.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(LiveCommandReceiptRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveCommandReceiptRecordImpl extends LiveCommandReceiptRecord {
  _LiveCommandReceiptRecordImpl({
    _i1.UuidValue? id,
    required String actorKey,
    required _i1.UuidValue commandId,
    required bool accepted,
    String? message,
    int? eventCursor,
    DateTime? createdAt,
  }) : super._(
         id: id,
         actorKey: actorKey,
         commandId: commandId,
         accepted: accepted,
         message: message,
         eventCursor: eventCursor,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LiveCommandReceiptRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveCommandReceiptRecord copyWith({
    Object? id = _Undefined,
    String? actorKey,
    _i1.UuidValue? commandId,
    bool? accepted,
    Object? message = _Undefined,
    Object? eventCursor = _Undefined,
    DateTime? createdAt,
  }) {
    return LiveCommandReceiptRecord(
      id: id is _i1.UuidValue? ? id : this.id,
      actorKey: actorKey ?? this.actorKey,
      commandId: commandId ?? this.commandId,
      accepted: accepted ?? this.accepted,
      message: message is String? ? message : this.message,
      eventCursor: eventCursor is int? ? eventCursor : this.eventCursor,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class LiveCommandReceiptRecordUpdateTable
    extends _i1.UpdateTable<LiveCommandReceiptRecordTable> {
  LiveCommandReceiptRecordUpdateTable(super.table);

  _i1.ColumnValue<String, String> actorKey(String value) => _i1.ColumnValue(
    table.actorKey,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> commandId(
    _i1.UuidValue value,
  ) => _i1.ColumnValue(
    table.commandId,
    value,
  );

  _i1.ColumnValue<bool, bool> accepted(bool value) => _i1.ColumnValue(
    table.accepted,
    value,
  );

  _i1.ColumnValue<String, String> message(String? value) => _i1.ColumnValue(
    table.message,
    value,
  );

  _i1.ColumnValue<int, int> eventCursor(int? value) => _i1.ColumnValue(
    table.eventCursor,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class LiveCommandReceiptRecordTable extends _i1.Table<_i1.UuidValue?> {
  LiveCommandReceiptRecordTable({super.tableRelation})
    : super(tableName: 'serverpod_live_command_receipt') {
    updateTable = LiveCommandReceiptRecordUpdateTable(this);
    actorKey = _i1.ColumnString(
      'actorKey',
      this,
    );
    commandId = _i1.ColumnUuid(
      'commandId',
      this,
    );
    accepted = _i1.ColumnBool(
      'accepted',
      this,
    );
    message = _i1.ColumnString(
      'message',
      this,
    );
    eventCursor = _i1.ColumnInt(
      'eventCursor',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final LiveCommandReceiptRecordUpdateTable updateTable;

  late final _i1.ColumnString actorKey;

  late final _i1.ColumnUuid commandId;

  late final _i1.ColumnBool accepted;

  late final _i1.ColumnString message;

  late final _i1.ColumnInt eventCursor;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    actorKey,
    commandId,
    accepted,
    message,
    eventCursor,
    createdAt,
  ];
}

class LiveCommandReceiptRecordInclude extends _i1.IncludeObject {
  LiveCommandReceiptRecordInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<_i1.UuidValue?> get table => LiveCommandReceiptRecord.t;
}

class LiveCommandReceiptRecordIncludeList extends _i1.IncludeList {
  LiveCommandReceiptRecordIncludeList._({
    _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LiveCommandReceiptRecord.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<_i1.UuidValue?> get table => LiveCommandReceiptRecord.t;
}

class LiveCommandReceiptRecordRepository {
  const LiveCommandReceiptRecordRepository._();

  /// Returns a list of [LiveCommandReceiptRecord]s matching the given query parameters.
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
  Future<List<LiveCommandReceiptRecord>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveCommandReceiptRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveCommandReceiptRecordTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LiveCommandReceiptRecord>(
      where: where?.call(LiveCommandReceiptRecord.t),
      orderBy: orderBy?.call(LiveCommandReceiptRecord.t),
      orderByList: orderByList?.call(LiveCommandReceiptRecord.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [LiveCommandReceiptRecord] matching the given query parameters.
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
  Future<LiveCommandReceiptRecord?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable>? where,
    int? offset,
    _i1.OrderByBuilder<LiveCommandReceiptRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveCommandReceiptRecordTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LiveCommandReceiptRecord>(
      where: where?.call(LiveCommandReceiptRecord.t),
      orderBy: orderBy?.call(LiveCommandReceiptRecord.t),
      orderByList: orderByList?.call(LiveCommandReceiptRecord.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LiveCommandReceiptRecord] by its [id] or null if no such row exists.
  Future<LiveCommandReceiptRecord?> findById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LiveCommandReceiptRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LiveCommandReceiptRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [LiveCommandReceiptRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<LiveCommandReceiptRecord>> insert(
    _i1.DatabaseSession session,
    List<LiveCommandReceiptRecord> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<LiveCommandReceiptRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [LiveCommandReceiptRecord] and returns the inserted row.
  ///
  /// The returned [LiveCommandReceiptRecord] will have its `id` field set.
  Future<LiveCommandReceiptRecord> insertRow(
    _i1.DatabaseSession session,
    LiveCommandReceiptRecord row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<LiveCommandReceiptRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [LiveCommandReceiptRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<LiveCommandReceiptRecord>> update(
    _i1.DatabaseSession session,
    List<LiveCommandReceiptRecord> rows, {
    _i1.ColumnSelections<LiveCommandReceiptRecordTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<LiveCommandReceiptRecord>(
      rows,
      columns: columns?.call(LiveCommandReceiptRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveCommandReceiptRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LiveCommandReceiptRecord> updateRow(
    _i1.DatabaseSession session,
    LiveCommandReceiptRecord row, {
    _i1.ColumnSelections<LiveCommandReceiptRecordTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<LiveCommandReceiptRecord>(
      row,
      columns: columns?.call(LiveCommandReceiptRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveCommandReceiptRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LiveCommandReceiptRecord?> updateById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    required _i1.ColumnValueListBuilder<LiveCommandReceiptRecordUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<LiveCommandReceiptRecord>(
      id,
      columnValues: columnValues(LiveCommandReceiptRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LiveCommandReceiptRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<LiveCommandReceiptRecord>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<LiveCommandReceiptRecordUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveCommandReceiptRecordTable>? orderBy,
    _i1.OrderByListBuilder<LiveCommandReceiptRecordTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<LiveCommandReceiptRecord>(
      columnValues: columnValues(LiveCommandReceiptRecord.t.updateTable),
      where: where(LiveCommandReceiptRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveCommandReceiptRecord.t),
      orderByList: orderByList?.call(LiveCommandReceiptRecord.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [LiveCommandReceiptRecord]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<LiveCommandReceiptRecord>> delete(
    _i1.DatabaseSession session,
    List<LiveCommandReceiptRecord> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<LiveCommandReceiptRecord>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [LiveCommandReceiptRecord].
  Future<LiveCommandReceiptRecord> deleteRow(
    _i1.DatabaseSession session,
    LiveCommandReceiptRecord row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LiveCommandReceiptRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<LiveCommandReceiptRecord>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<LiveCommandReceiptRecord>(
      where: where(LiveCommandReceiptRecord.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<LiveCommandReceiptRecord>(
      where: where?.call(LiveCommandReceiptRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LiveCommandReceiptRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LiveCommandReceiptRecordTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LiveCommandReceiptRecord>(
      where: where(LiveCommandReceiptRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
