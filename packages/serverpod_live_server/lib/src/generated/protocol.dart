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
import 'live_durable_event.dart' as _i4;
import 'live_event.dart' as _i5;
import 'live_frame.dart' as _i6;
import 'live_frame_kind.dart' as _i7;
import 'live_subscription.dart' as _i8;
export 'live_channel_cursor.dart';
export 'live_durable_event.dart';
export 'live_event.dart';
export 'live_frame.dart';
export 'live_frame_kind.dart';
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
    if (t == _i4.LiveDurableEvent) {
      return _i4.LiveDurableEvent.fromJson(data) as T;
    }
    if (t == _i5.LiveEvent) {
      return _i5.LiveEvent.fromJson(data) as T;
    }
    if (t == _i6.LiveFrame) {
      return _i6.LiveFrame.fromJson(data) as T;
    }
    if (t == _i7.LiveFrameKind) {
      return _i7.LiveFrameKind.fromJson(data) as T;
    }
    if (t == _i8.LiveSubscription) {
      return _i8.LiveSubscription.fromJson(data) as T;
    }
    if (t == _i1.getType<_i3.LiveChannelCursor?>()) {
      return (data != null ? _i3.LiveChannelCursor.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.LiveDurableEvent?>()) {
      return (data != null ? _i4.LiveDurableEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.LiveEvent?>()) {
      return (data != null ? _i5.LiveEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.LiveFrame?>()) {
      return (data != null ? _i6.LiveFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.LiveFrameKind?>()) {
      return (data != null ? _i7.LiveFrameKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.LiveSubscription?>()) {
      return (data != null ? _i8.LiveSubscription.fromJson(data) : null) as T;
    }
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i3.LiveChannelCursor => 'LiveChannelCursor',
      _i4.LiveDurableEvent => 'LiveDurableEvent',
      _i5.LiveEvent => 'LiveEvent',
      _i6.LiveFrame => 'LiveFrame',
      _i7.LiveFrameKind => 'LiveFrameKind',
      _i8.LiveSubscription => 'LiveSubscription',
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
      case _i4.LiveDurableEvent():
        return 'LiveDurableEvent';
      case _i5.LiveEvent():
        return 'LiveEvent';
      case _i6.LiveFrame():
        return 'LiveFrame';
      case _i7.LiveFrameKind():
        return 'LiveFrameKind';
      case _i8.LiveSubscription():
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
    if (dataClassName == 'LiveDurableEvent') {
      return deserialize<_i4.LiveDurableEvent>(data['data']);
    }
    if (dataClassName == 'LiveEvent') {
      return deserialize<_i5.LiveEvent>(data['data']);
    }
    if (dataClassName == 'LiveFrame') {
      return deserialize<_i6.LiveFrame>(data['data']);
    }
    if (dataClassName == 'LiveFrameKind') {
      return deserialize<_i7.LiveFrameKind>(data['data']);
    }
    if (dataClassName == 'LiveSubscription') {
      return deserialize<_i8.LiveSubscription>(data['data']);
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
      case _i4.LiveDurableEvent:
        return _i4.LiveDurableEvent.t;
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
