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

/// Internal durable event record. Storage metadata is not sent to clients.
abstract class LiveDurableEvent
    implements _i1.TableRow<_i1.UuidValue?>, _i1.ProtocolSerialization {
  LiveDurableEvent._({
    this.id,
    required this.channel,
    required this.cursor,
    required this.eventType,
    required this.payloadJson,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory LiveDurableEvent({
    _i1.UuidValue? id,
    required String channel,
    required int cursor,
    required String eventType,
    required String payloadJson,
    DateTime? createdAt,
  }) = _LiveDurableEventImpl;

  factory LiveDurableEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveDurableEvent(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      channel: jsonSerialization['channel'] as String,
      cursor: jsonSerialization['cursor'] as int,
      eventType: jsonSerialization['eventType'] as String,
      payloadJson: jsonSerialization['payloadJson'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = LiveDurableEventTable();

  static const db = LiveDurableEventRepository._();

  @override
  _i1.UuidValue? id;

  String channel;

  int cursor;

  String eventType;

  String payloadJson;

  DateTime createdAt;

  @override
  _i1.Table<_i1.UuidValue?> get table => t;

  /// Returns a shallow copy of this [LiveDurableEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveDurableEvent copyWith({
    _i1.UuidValue? id,
    String? channel,
    int? cursor,
    String? eventType,
    String? payloadJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveDurableEvent',
      if (id != null) 'id': id?.toJson(),
      'channel': channel,
      'cursor': cursor,
      'eventType': eventType,
      'payloadJson': payloadJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveDurableEvent',
      if (id != null) 'id': id?.toJson(),
      'channel': channel,
      'cursor': cursor,
      'eventType': eventType,
      'payloadJson': payloadJson,
      'createdAt': createdAt.toJson(),
    };
  }

  static LiveDurableEventInclude include() {
    return LiveDurableEventInclude._();
  }

  static LiveDurableEventIncludeList includeList({
    _i1.WhereExpressionBuilder<LiveDurableEventTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveDurableEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveDurableEventTable>? orderByList,
    LiveDurableEventInclude? include,
  }) {
    return LiveDurableEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveDurableEvent.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(LiveDurableEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveDurableEventImpl extends LiveDurableEvent {
  _LiveDurableEventImpl({
    _i1.UuidValue? id,
    required String channel,
    required int cursor,
    required String eventType,
    required String payloadJson,
    DateTime? createdAt,
  }) : super._(
         id: id,
         channel: channel,
         cursor: cursor,
         eventType: eventType,
         payloadJson: payloadJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LiveDurableEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveDurableEvent copyWith({
    Object? id = _Undefined,
    String? channel,
    int? cursor,
    String? eventType,
    String? payloadJson,
    DateTime? createdAt,
  }) {
    return LiveDurableEvent(
      id: id is _i1.UuidValue? ? id : this.id,
      channel: channel ?? this.channel,
      cursor: cursor ?? this.cursor,
      eventType: eventType ?? this.eventType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class LiveDurableEventUpdateTable
    extends _i1.UpdateTable<LiveDurableEventTable> {
  LiveDurableEventUpdateTable(super.table);

  _i1.ColumnValue<String, String> channel(String value) => _i1.ColumnValue(
    table.channel,
    value,
  );

  _i1.ColumnValue<int, int> cursor(int value) => _i1.ColumnValue(
    table.cursor,
    value,
  );

  _i1.ColumnValue<String, String> eventType(String value) => _i1.ColumnValue(
    table.eventType,
    value,
  );

  _i1.ColumnValue<String, String> payloadJson(String value) => _i1.ColumnValue(
    table.payloadJson,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class LiveDurableEventTable extends _i1.Table<_i1.UuidValue?> {
  LiveDurableEventTable({super.tableRelation})
    : super(tableName: 'serverpod_live_durable_event') {
    updateTable = LiveDurableEventUpdateTable(this);
    channel = _i1.ColumnString(
      'channel',
      this,
    );
    cursor = _i1.ColumnInt(
      'cursor',
      this,
    );
    eventType = _i1.ColumnString(
      'eventType',
      this,
    );
    payloadJson = _i1.ColumnString(
      'payloadJson',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final LiveDurableEventUpdateTable updateTable;

  late final _i1.ColumnString channel;

  late final _i1.ColumnInt cursor;

  late final _i1.ColumnString eventType;

  late final _i1.ColumnString payloadJson;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    channel,
    cursor,
    eventType,
    payloadJson,
    createdAt,
  ];
}

class LiveDurableEventInclude extends _i1.IncludeObject {
  LiveDurableEventInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<_i1.UuidValue?> get table => LiveDurableEvent.t;
}

class LiveDurableEventIncludeList extends _i1.IncludeList {
  LiveDurableEventIncludeList._({
    _i1.WhereExpressionBuilder<LiveDurableEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LiveDurableEvent.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<_i1.UuidValue?> get table => LiveDurableEvent.t;
}

class LiveDurableEventRepository {
  const LiveDurableEventRepository._();

  /// Returns a list of [LiveDurableEvent]s matching the given query parameters.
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
  Future<List<LiveDurableEvent>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveDurableEventTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveDurableEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveDurableEventTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LiveDurableEvent>(
      where: where?.call(LiveDurableEvent.t),
      orderBy: orderBy?.call(LiveDurableEvent.t),
      orderByList: orderByList?.call(LiveDurableEvent.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [LiveDurableEvent] matching the given query parameters.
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
  Future<LiveDurableEvent?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveDurableEventTable>? where,
    int? offset,
    _i1.OrderByBuilder<LiveDurableEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LiveDurableEventTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LiveDurableEvent>(
      where: where?.call(LiveDurableEvent.t),
      orderBy: orderBy?.call(LiveDurableEvent.t),
      orderByList: orderByList?.call(LiveDurableEvent.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LiveDurableEvent] by its [id] or null if no such row exists.
  Future<LiveDurableEvent?> findById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LiveDurableEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LiveDurableEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [LiveDurableEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<LiveDurableEvent>> insert(
    _i1.DatabaseSession session,
    List<LiveDurableEvent> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<LiveDurableEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [LiveDurableEvent] and returns the inserted row.
  ///
  /// The returned [LiveDurableEvent] will have its `id` field set.
  Future<LiveDurableEvent> insertRow(
    _i1.DatabaseSession session,
    LiveDurableEvent row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<LiveDurableEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [LiveDurableEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<LiveDurableEvent>> update(
    _i1.DatabaseSession session,
    List<LiveDurableEvent> rows, {
    _i1.ColumnSelections<LiveDurableEventTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<LiveDurableEvent>(
      rows,
      columns: columns?.call(LiveDurableEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveDurableEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LiveDurableEvent> updateRow(
    _i1.DatabaseSession session,
    LiveDurableEvent row, {
    _i1.ColumnSelections<LiveDurableEventTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<LiveDurableEvent>(
      row,
      columns: columns?.call(LiveDurableEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiveDurableEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LiveDurableEvent?> updateById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    required _i1.ColumnValueListBuilder<LiveDurableEventUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<LiveDurableEvent>(
      id,
      columnValues: columnValues(LiveDurableEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LiveDurableEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<LiveDurableEvent>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<LiveDurableEventUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<LiveDurableEventTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LiveDurableEventTable>? orderBy,
    _i1.OrderByListBuilder<LiveDurableEventTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<LiveDurableEvent>(
      columnValues: columnValues(LiveDurableEvent.t.updateTable),
      where: where(LiveDurableEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiveDurableEvent.t),
      orderByList: orderByList?.call(LiveDurableEvent.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [LiveDurableEvent]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<LiveDurableEvent>> delete(
    _i1.DatabaseSession session,
    List<LiveDurableEvent> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<LiveDurableEvent>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [LiveDurableEvent].
  Future<LiveDurableEvent> deleteRow(
    _i1.DatabaseSession session,
    LiveDurableEvent row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LiveDurableEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<LiveDurableEvent>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LiveDurableEventTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<LiveDurableEvent>(
      where: where(LiveDurableEvent.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LiveDurableEventTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<LiveDurableEvent>(
      where: where?.call(LiveDurableEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LiveDurableEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LiveDurableEventTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LiveDurableEvent>(
      where: where(LiveDurableEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
