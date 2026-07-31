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

/// A persisted canvas shape in the collaborative canvas.
abstract class CanvasShape
    implements _i1.TableRow<_i1.UuidValue?>, _i1.ProtocolSerialization {
  CanvasShape._({
    this.id,
    required this.canvasId,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.color,
    this.strokePointsJson,
    required this.position,
  });

  factory CanvasShape({
    _i1.UuidValue? id,
    required String canvasId,
    required String type,
    required double x,
    required double y,
    required double width,
    required double height,
    required int color,
    String? strokePointsJson,
    required int position,
  }) = _CanvasShapeImpl;

  factory CanvasShape.fromJson(Map<String, dynamic> jsonSerialization) {
    return CanvasShape(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      canvasId: jsonSerialization['canvasId'] as String,
      type: jsonSerialization['type'] as String,
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
      width: (jsonSerialization['width'] as num).toDouble(),
      height: (jsonSerialization['height'] as num).toDouble(),
      color: jsonSerialization['color'] as int,
      strokePointsJson: jsonSerialization['strokePointsJson'] as String?,
      position: jsonSerialization['position'] as int,
    );
  }

  static final t = CanvasShapeTable();

  static const db = CanvasShapeRepository._();

  @override
  _i1.UuidValue? id;

  String canvasId;

  String type;

  double x;

  double y;

  double width;

  double height;

  int color;

  String? strokePointsJson;

  int position;

  @override
  _i1.Table<_i1.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CanvasShape]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CanvasShape copyWith({
    _i1.UuidValue? id,
    String? canvasId,
    String? type,
    double? x,
    double? y,
    double? width,
    double? height,
    int? color,
    String? strokePointsJson,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CanvasShape',
      if (id != null) 'id': id?.toJson(),
      'canvasId': canvasId,
      'type': type,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'color': color,
      if (strokePointsJson != null) 'strokePointsJson': strokePointsJson,
      'position': position,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CanvasShape',
      if (id != null) 'id': id?.toJson(),
      'canvasId': canvasId,
      'type': type,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'color': color,
      if (strokePointsJson != null) 'strokePointsJson': strokePointsJson,
      'position': position,
    };
  }

  static CanvasShapeInclude include() {
    return CanvasShapeInclude._();
  }

  static CanvasShapeIncludeList includeList({
    _i1.WhereExpressionBuilder<CanvasShapeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CanvasShapeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CanvasShapeTable>? orderByList,
    CanvasShapeInclude? include,
  }) {
    return CanvasShapeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CanvasShape.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CanvasShape.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CanvasShapeImpl extends CanvasShape {
  _CanvasShapeImpl({
    _i1.UuidValue? id,
    required String canvasId,
    required String type,
    required double x,
    required double y,
    required double width,
    required double height,
    required int color,
    String? strokePointsJson,
    required int position,
  }) : super._(
         id: id,
         canvasId: canvasId,
         type: type,
         x: x,
         y: y,
         width: width,
         height: height,
         color: color,
         strokePointsJson: strokePointsJson,
         position: position,
       );

  /// Returns a shallow copy of this [CanvasShape]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CanvasShape copyWith({
    Object? id = _Undefined,
    String? canvasId,
    String? type,
    double? x,
    double? y,
    double? width,
    double? height,
    int? color,
    Object? strokePointsJson = _Undefined,
    int? position,
  }) {
    return CanvasShape(
      id: id is _i1.UuidValue? ? id : this.id,
      canvasId: canvasId ?? this.canvasId,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      color: color ?? this.color,
      strokePointsJson: strokePointsJson is String?
          ? strokePointsJson
          : this.strokePointsJson,
      position: position ?? this.position,
    );
  }
}

class CanvasShapeUpdateTable extends _i1.UpdateTable<CanvasShapeTable> {
  CanvasShapeUpdateTable(super.table);

  _i1.ColumnValue<String, String> canvasId(String value) => _i1.ColumnValue(
    table.canvasId,
    value,
  );

  _i1.ColumnValue<String, String> type(String value) => _i1.ColumnValue(
    table.type,
    value,
  );

  _i1.ColumnValue<double, double> x(double value) => _i1.ColumnValue(
    table.x,
    value,
  );

  _i1.ColumnValue<double, double> y(double value) => _i1.ColumnValue(
    table.y,
    value,
  );

  _i1.ColumnValue<double, double> width(double value) => _i1.ColumnValue(
    table.width,
    value,
  );

  _i1.ColumnValue<double, double> height(double value) => _i1.ColumnValue(
    table.height,
    value,
  );

  _i1.ColumnValue<int, int> color(int value) => _i1.ColumnValue(
    table.color,
    value,
  );

  _i1.ColumnValue<String, String> strokePointsJson(String? value) =>
      _i1.ColumnValue(
        table.strokePointsJson,
        value,
      );

  _i1.ColumnValue<int, int> position(int value) => _i1.ColumnValue(
    table.position,
    value,
  );
}

class CanvasShapeTable extends _i1.Table<_i1.UuidValue?> {
  CanvasShapeTable({super.tableRelation}) : super(tableName: 'canvas_shape') {
    updateTable = CanvasShapeUpdateTable(this);
    canvasId = _i1.ColumnString(
      'canvasId',
      this,
    );
    type = _i1.ColumnString(
      'type',
      this,
    );
    x = _i1.ColumnDouble(
      'x',
      this,
    );
    y = _i1.ColumnDouble(
      'y',
      this,
    );
    width = _i1.ColumnDouble(
      'width',
      this,
    );
    height = _i1.ColumnDouble(
      'height',
      this,
    );
    color = _i1.ColumnInt(
      'color',
      this,
    );
    strokePointsJson = _i1.ColumnString(
      'strokePointsJson',
      this,
    );
    position = _i1.ColumnInt(
      'position',
      this,
    );
  }

  late final CanvasShapeUpdateTable updateTable;

  late final _i1.ColumnString canvasId;

  late final _i1.ColumnString type;

  late final _i1.ColumnDouble x;

  late final _i1.ColumnDouble y;

  late final _i1.ColumnDouble width;

  late final _i1.ColumnDouble height;

  late final _i1.ColumnInt color;

  late final _i1.ColumnString strokePointsJson;

  late final _i1.ColumnInt position;

  @override
  List<_i1.Column> get columns => [
    id,
    canvasId,
    type,
    x,
    y,
    width,
    height,
    color,
    strokePointsJson,
    position,
  ];
}

class CanvasShapeInclude extends _i1.IncludeObject {
  CanvasShapeInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<_i1.UuidValue?> get table => CanvasShape.t;
}

class CanvasShapeIncludeList extends _i1.IncludeList {
  CanvasShapeIncludeList._({
    _i1.WhereExpressionBuilder<CanvasShapeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CanvasShape.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<_i1.UuidValue?> get table => CanvasShape.t;
}

class CanvasShapeRepository {
  const CanvasShapeRepository._();

  /// Returns a list of [CanvasShape]s matching the given query parameters.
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
  Future<List<CanvasShape>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CanvasShapeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CanvasShapeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CanvasShapeTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CanvasShape>(
      where: where?.call(CanvasShape.t),
      orderBy: orderBy?.call(CanvasShape.t),
      orderByList: orderByList?.call(CanvasShape.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CanvasShape] matching the given query parameters.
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
  Future<CanvasShape?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CanvasShapeTable>? where,
    int? offset,
    _i1.OrderByBuilder<CanvasShapeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CanvasShapeTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CanvasShape>(
      where: where?.call(CanvasShape.t),
      orderBy: orderBy?.call(CanvasShape.t),
      orderByList: orderByList?.call(CanvasShape.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CanvasShape] by its [id] or null if no such row exists.
  Future<CanvasShape?> findById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CanvasShape>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CanvasShape]s in the list and returns the inserted rows.
  ///
  /// The returned [CanvasShape]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CanvasShape>> insert(
    _i1.DatabaseSession session,
    List<CanvasShape> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CanvasShape>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CanvasShape] and returns the inserted row.
  ///
  /// The returned [CanvasShape] will have its `id` field set.
  Future<CanvasShape> insertRow(
    _i1.DatabaseSession session,
    CanvasShape row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CanvasShape>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CanvasShape]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CanvasShape>> update(
    _i1.DatabaseSession session,
    List<CanvasShape> rows, {
    _i1.ColumnSelections<CanvasShapeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CanvasShape>(
      rows,
      columns: columns?.call(CanvasShape.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CanvasShape]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CanvasShape> updateRow(
    _i1.DatabaseSession session,
    CanvasShape row, {
    _i1.ColumnSelections<CanvasShapeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CanvasShape>(
      row,
      columns: columns?.call(CanvasShape.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CanvasShape] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CanvasShape?> updateById(
    _i1.DatabaseSession session,
    _i1.UuidValue id, {
    required _i1.ColumnValueListBuilder<CanvasShapeUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CanvasShape>(
      id,
      columnValues: columnValues(CanvasShape.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CanvasShape]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CanvasShape>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CanvasShapeUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<CanvasShapeTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CanvasShapeTable>? orderBy,
    _i1.OrderByListBuilder<CanvasShapeTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CanvasShape>(
      columnValues: columnValues(CanvasShape.t.updateTable),
      where: where(CanvasShape.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CanvasShape.t),
      orderByList: orderByList?.call(CanvasShape.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CanvasShape]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CanvasShape>> delete(
    _i1.DatabaseSession session,
    List<CanvasShape> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CanvasShape>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CanvasShape].
  Future<CanvasShape> deleteRow(
    _i1.DatabaseSession session,
    CanvasShape row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CanvasShape>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CanvasShape>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CanvasShapeTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CanvasShape>(
      where: where(CanvasShape.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CanvasShapeTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CanvasShape>(
      where: where?.call(CanvasShape.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CanvasShape] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CanvasShapeTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CanvasShape>(
      where: where(CanvasShape.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
