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
import 'package:serverpod/protocol.dart' as _i2;
import 'live_channel_cursor.dart' as _i3;
import 'live_command_receipt.dart' as _i4;
import 'live_command_receipt_record.dart' as _i5;
import 'live_command_request.dart' as _i6;
import 'live_durable_event.dart' as _i7;
import 'live_event.dart' as _i8;
import 'live_frame.dart' as _i9;
import 'live_frame_kind.dart' as _i10;
import 'live_participant.dart' as _i11;
import 'live_presence_frame.dart' as _i12;
import 'live_presence_frame_kind.dart' as _i13;
import 'live_presence_join.dart' as _i14;
import 'live_subscription.dart' as _i15;
export 'live_channel_cursor.dart';
export 'live_command_receipt.dart';
export 'live_command_receipt_record.dart';
export 'live_command_request.dart';
export 'live_durable_event.dart';
export 'live_event.dart';
export 'live_frame.dart';
export 'live_frame_kind.dart';
export 'live_participant.dart';
export 'live_presence_frame.dart';
export 'live_presence_frame_kind.dart';
export 'live_presence_join.dart';
export 'live_subscription.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    _i2.TableDefinition(
      name: 'serverpod_live_channel_cursor',
      dartName: 'LiveChannelCursor',
      schema: 'public',
      module: 'serverpod_live',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'gen_random_uuid_v7()',
        ),
        _i2.ColumnDefinition(
          name: 'channel',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'cursor',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'serverpod_live_channel_cursor_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'serverpod_live_channel_cursor_channel_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'channel',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'serverpod_live_command_receipt',
      dartName: 'LiveCommandReceiptRecord',
      schema: 'public',
      module: 'serverpod_live',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'gen_random_uuid_v7()',
        ),
        _i2.ColumnDefinition(
          name: 'actorKey',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'commandId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'accepted',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'message',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'eventCursor',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'CURRENT_TIMESTAMP',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'serverpod_live_command_receipt_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'serverpod_live_command_receipt_actor_command_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'actorKey',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'commandId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'serverpod_live_durable_event',
      dartName: 'LiveDurableEvent',
      schema: 'public',
      module: 'serverpod_live',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'gen_random_uuid_v7()',
        ),
        _i2.ColumnDefinition(
          name: 'channel',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'cursor',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'eventType',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'payloadJson',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'CURRENT_TIMESTAMP',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'serverpod_live_durable_event_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'serverpod_live_durable_event_channel_cursor_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'channel',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'cursor',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'serverpod_live_durable_event_channel_cursor',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'channel',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'cursor',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    if (className == null) return null;
    if (!className.startsWith('serverpod_live.')) return className;
    return className.substring(15);
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i3.LiveChannelCursor) {
      return _i3.LiveChannelCursor.fromJson(data) as T;
    }
    if (t == _i4.LiveCommandReceipt) {
      return _i4.LiveCommandReceipt.fromJson(data) as T;
    }
    if (t == _i5.LiveCommandReceiptRecord) {
      return _i5.LiveCommandReceiptRecord.fromJson(data) as T;
    }
    if (t == _i6.LiveCommandRequest) {
      return _i6.LiveCommandRequest.fromJson(data) as T;
    }
    if (t == _i7.LiveDurableEvent) {
      return _i7.LiveDurableEvent.fromJson(data) as T;
    }
    if (t == _i8.LiveEvent) {
      return _i8.LiveEvent.fromJson(data) as T;
    }
    if (t == _i9.LiveFrame) {
      return _i9.LiveFrame.fromJson(data) as T;
    }
    if (t == _i10.LiveFrameKind) {
      return _i10.LiveFrameKind.fromJson(data) as T;
    }
    if (t == _i11.LiveParticipant) {
      return _i11.LiveParticipant.fromJson(data) as T;
    }
    if (t == _i12.LivePresenceFrame) {
      return _i12.LivePresenceFrame.fromJson(data) as T;
    }
    if (t == _i13.LivePresenceFrameKind) {
      return _i13.LivePresenceFrameKind.fromJson(data) as T;
    }
    if (t == _i14.LivePresenceJoin) {
      return _i14.LivePresenceJoin.fromJson(data) as T;
    }
    if (t == _i15.LiveSubscription) {
      return _i15.LiveSubscription.fromJson(data) as T;
    }
    if (t == _i1.getType<_i3.LiveChannelCursor?>()) {
      return (data != null ? _i3.LiveChannelCursor.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.LiveCommandReceipt?>()) {
      return (data != null ? _i4.LiveCommandReceipt.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.LiveCommandReceiptRecord?>()) {
      return (data != null ? _i5.LiveCommandReceiptRecord.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i6.LiveCommandRequest?>()) {
      return (data != null ? _i6.LiveCommandRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.LiveDurableEvent?>()) {
      return (data != null ? _i7.LiveDurableEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.LiveEvent?>()) {
      return (data != null ? _i8.LiveEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.LiveFrame?>()) {
      return (data != null ? _i9.LiveFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.LiveFrameKind?>()) {
      return (data != null ? _i10.LiveFrameKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.LiveParticipant?>()) {
      return (data != null ? _i11.LiveParticipant.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.LivePresenceFrame?>()) {
      return (data != null ? _i12.LivePresenceFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.LivePresenceFrameKind?>()) {
      return (data != null ? _i13.LivePresenceFrameKind.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i14.LivePresenceJoin?>()) {
      return (data != null ? _i14.LivePresenceJoin.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.LiveSubscription?>()) {
      return (data != null ? _i15.LiveSubscription.fromJson(data) : null) as T;
    }
    if (t == List<_i11.LiveParticipant>) {
      return (data as List)
              .map((e) => deserialize<_i11.LiveParticipant>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i11.LiveParticipant>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i11.LiveParticipant>(e))
                    .toList()
              : null)
          as T;
    }
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i3.LiveChannelCursor => 'LiveChannelCursor',
      _i4.LiveCommandReceipt => 'LiveCommandReceipt',
      _i5.LiveCommandReceiptRecord => 'LiveCommandReceiptRecord',
      _i6.LiveCommandRequest => 'LiveCommandRequest',
      _i7.LiveDurableEvent => 'LiveDurableEvent',
      _i8.LiveEvent => 'LiveEvent',
      _i9.LiveFrame => 'LiveFrame',
      _i10.LiveFrameKind => 'LiveFrameKind',
      _i11.LiveParticipant => 'LiveParticipant',
      _i12.LivePresenceFrame => 'LivePresenceFrame',
      _i13.LivePresenceFrameKind => 'LivePresenceFrameKind',
      _i14.LivePresenceJoin => 'LivePresenceJoin',
      _i15.LiveSubscription => 'LiveSubscription',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'serverpod_live.',
        '',
      );
    }

    switch (data) {
      case _i3.LiveChannelCursor():
        return 'LiveChannelCursor';
      case _i4.LiveCommandReceipt():
        return 'LiveCommandReceipt';
      case _i5.LiveCommandReceiptRecord():
        return 'LiveCommandReceiptRecord';
      case _i6.LiveCommandRequest():
        return 'LiveCommandRequest';
      case _i7.LiveDurableEvent():
        return 'LiveDurableEvent';
      case _i8.LiveEvent():
        return 'LiveEvent';
      case _i9.LiveFrame():
        return 'LiveFrame';
      case _i10.LiveFrameKind():
        return 'LiveFrameKind';
      case _i11.LiveParticipant():
        return 'LiveParticipant';
      case _i12.LivePresenceFrame():
        return 'LivePresenceFrame';
      case _i13.LivePresenceFrameKind():
        return 'LivePresenceFrameKind';
      case _i14.LivePresenceJoin():
        return 'LivePresenceJoin';
      case _i15.LiveSubscription():
        return 'LiveSubscription';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'LiveChannelCursor') {
      return deserialize<_i3.LiveChannelCursor>(data['data']);
    }
    if (dataClassName == 'LiveCommandReceipt') {
      return deserialize<_i4.LiveCommandReceipt>(data['data']);
    }
    if (dataClassName == 'LiveCommandReceiptRecord') {
      return deserialize<_i5.LiveCommandReceiptRecord>(data['data']);
    }
    if (dataClassName == 'LiveCommandRequest') {
      return deserialize<_i6.LiveCommandRequest>(data['data']);
    }
    if (dataClassName == 'LiveDurableEvent') {
      return deserialize<_i7.LiveDurableEvent>(data['data']);
    }
    if (dataClassName == 'LiveEvent') {
      return deserialize<_i8.LiveEvent>(data['data']);
    }
    if (dataClassName == 'LiveFrame') {
      return deserialize<_i9.LiveFrame>(data['data']);
    }
    if (dataClassName == 'LiveFrameKind') {
      return deserialize<_i10.LiveFrameKind>(data['data']);
    }
    if (dataClassName == 'LiveParticipant') {
      return deserialize<_i11.LiveParticipant>(data['data']);
    }
    if (dataClassName == 'LivePresenceFrame') {
      return deserialize<_i12.LivePresenceFrame>(data['data']);
    }
    if (dataClassName == 'LivePresenceFrameKind') {
      return deserialize<_i13.LivePresenceFrameKind>(data['data']);
    }
    if (dataClassName == 'LivePresenceJoin') {
      return deserialize<_i14.LivePresenceJoin>(data['data']);
    }
    if (dataClassName == 'LiveSubscription') {
      return deserialize<_i15.LiveSubscription>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i3.LiveChannelCursor:
        return _i3.LiveChannelCursor.t;
      case _i5.LiveCommandReceiptRecord:
        return _i5.LiveCommandReceiptRecord.t;
      case _i7.LiveDurableEvent:
        return _i7.LiveDurableEvent.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'serverpod_live';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i2.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
