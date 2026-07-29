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
import 'live_channel_cursor.dart' as _i2;
import 'live_durable_event.dart' as _i3;
import 'live_event.dart' as _i4;
import 'live_frame.dart' as _i5;
import 'live_frame_kind.dart' as _i6;
import 'live_subscription.dart' as _i7;
export 'live_channel_cursor.dart';
export 'live_durable_event.dart';
export 'live_event.dart';
export 'live_frame.dart';
export 'live_frame_kind.dart';
export 'live_subscription.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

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

    if (t == _i2.LiveChannelCursor) {
      return _i2.LiveChannelCursor.fromJson(data) as T;
    }
    if (t == _i3.LiveDurableEvent) {
      return _i3.LiveDurableEvent.fromJson(data) as T;
    }
    if (t == _i4.LiveEvent) {
      return _i4.LiveEvent.fromJson(data) as T;
    }
    if (t == _i5.LiveFrame) {
      return _i5.LiveFrame.fromJson(data) as T;
    }
    if (t == _i6.LiveFrameKind) {
      return _i6.LiveFrameKind.fromJson(data) as T;
    }
    if (t == _i7.LiveSubscription) {
      return _i7.LiveSubscription.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.LiveChannelCursor?>()) {
      return (data != null ? _i2.LiveChannelCursor.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.LiveDurableEvent?>()) {
      return (data != null ? _i3.LiveDurableEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.LiveEvent?>()) {
      return (data != null ? _i4.LiveEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.LiveFrame?>()) {
      return (data != null ? _i5.LiveFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.LiveFrameKind?>()) {
      return (data != null ? _i6.LiveFrameKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.LiveSubscription?>()) {
      return (data != null ? _i7.LiveSubscription.fromJson(data) : null) as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.LiveChannelCursor => 'LiveChannelCursor',
      _i3.LiveDurableEvent => 'LiveDurableEvent',
      _i4.LiveEvent => 'LiveEvent',
      _i5.LiveFrame => 'LiveFrame',
      _i6.LiveFrameKind => 'LiveFrameKind',
      _i7.LiveSubscription => 'LiveSubscription',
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
      case _i2.LiveChannelCursor():
        return 'LiveChannelCursor';
      case _i3.LiveDurableEvent():
        return 'LiveDurableEvent';
      case _i4.LiveEvent():
        return 'LiveEvent';
      case _i5.LiveFrame():
        return 'LiveFrame';
      case _i6.LiveFrameKind():
        return 'LiveFrameKind';
      case _i7.LiveSubscription():
        return 'LiveSubscription';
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
      return deserialize<_i2.LiveChannelCursor>(data['data']);
    }
    if (dataClassName == 'LiveDurableEvent') {
      return deserialize<_i3.LiveDurableEvent>(data['data']);
    }
    if (dataClassName == 'LiveEvent') {
      return deserialize<_i4.LiveEvent>(data['data']);
    }
    if (dataClassName == 'LiveFrame') {
      return deserialize<_i5.LiveFrame>(data['data']);
    }
    if (dataClassName == 'LiveFrameKind') {
      return deserialize<_i6.LiveFrameKind>(data['data']);
    }
    if (dataClassName == 'LiveSubscription') {
      return deserialize<_i7.LiveSubscription>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
