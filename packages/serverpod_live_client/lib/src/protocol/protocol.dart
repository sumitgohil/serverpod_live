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
import 'live_command_receipt.dart' as _i3;
import 'live_command_receipt_record.dart' as _i4;
import 'live_command_request.dart' as _i5;
import 'live_durable_event.dart' as _i6;
import 'live_event.dart' as _i7;
import 'live_frame.dart' as _i8;
import 'live_frame_kind.dart' as _i9;
import 'live_participant.dart' as _i10;
import 'live_presence_frame.dart' as _i11;
import 'live_presence_frame_kind.dart' as _i12;
import 'live_presence_join.dart' as _i13;
import 'live_subscription.dart' as _i14;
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
    if (t == _i3.LiveCommandReceipt) {
      return _i3.LiveCommandReceipt.fromJson(data) as T;
    }
    if (t == _i4.LiveCommandReceiptRecord) {
      return _i4.LiveCommandReceiptRecord.fromJson(data) as T;
    }
    if (t == _i5.LiveCommandRequest) {
      return _i5.LiveCommandRequest.fromJson(data) as T;
    }
    if (t == _i6.LiveDurableEvent) {
      return _i6.LiveDurableEvent.fromJson(data) as T;
    }
    if (t == _i7.LiveEvent) {
      return _i7.LiveEvent.fromJson(data) as T;
    }
    if (t == _i8.LiveFrame) {
      return _i8.LiveFrame.fromJson(data) as T;
    }
    if (t == _i9.LiveFrameKind) {
      return _i9.LiveFrameKind.fromJson(data) as T;
    }
    if (t == _i10.LiveParticipant) {
      return _i10.LiveParticipant.fromJson(data) as T;
    }
    if (t == _i11.LivePresenceFrame) {
      return _i11.LivePresenceFrame.fromJson(data) as T;
    }
    if (t == _i12.LivePresenceFrameKind) {
      return _i12.LivePresenceFrameKind.fromJson(data) as T;
    }
    if (t == _i13.LivePresenceJoin) {
      return _i13.LivePresenceJoin.fromJson(data) as T;
    }
    if (t == _i14.LiveSubscription) {
      return _i14.LiveSubscription.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.LiveChannelCursor?>()) {
      return (data != null ? _i2.LiveChannelCursor.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.LiveCommandReceipt?>()) {
      return (data != null ? _i3.LiveCommandReceipt.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.LiveCommandReceiptRecord?>()) {
      return (data != null ? _i4.LiveCommandReceiptRecord.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i5.LiveCommandRequest?>()) {
      return (data != null ? _i5.LiveCommandRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.LiveDurableEvent?>()) {
      return (data != null ? _i6.LiveDurableEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.LiveEvent?>()) {
      return (data != null ? _i7.LiveEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.LiveFrame?>()) {
      return (data != null ? _i8.LiveFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.LiveFrameKind?>()) {
      return (data != null ? _i9.LiveFrameKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.LiveParticipant?>()) {
      return (data != null ? _i10.LiveParticipant.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.LivePresenceFrame?>()) {
      return (data != null ? _i11.LivePresenceFrame.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.LivePresenceFrameKind?>()) {
      return (data != null ? _i12.LivePresenceFrameKind.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.LivePresenceJoin?>()) {
      return (data != null ? _i13.LivePresenceJoin.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.LiveSubscription?>()) {
      return (data != null ? _i14.LiveSubscription.fromJson(data) : null) as T;
    }
    if (t == List<_i10.LiveParticipant>) {
      return (data as List)
              .map((e) => deserialize<_i10.LiveParticipant>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i10.LiveParticipant>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i10.LiveParticipant>(e))
                    .toList()
              : null)
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.LiveChannelCursor => 'LiveChannelCursor',
      _i3.LiveCommandReceipt => 'LiveCommandReceipt',
      _i4.LiveCommandReceiptRecord => 'LiveCommandReceiptRecord',
      _i5.LiveCommandRequest => 'LiveCommandRequest',
      _i6.LiveDurableEvent => 'LiveDurableEvent',
      _i7.LiveEvent => 'LiveEvent',
      _i8.LiveFrame => 'LiveFrame',
      _i9.LiveFrameKind => 'LiveFrameKind',
      _i10.LiveParticipant => 'LiveParticipant',
      _i11.LivePresenceFrame => 'LivePresenceFrame',
      _i12.LivePresenceFrameKind => 'LivePresenceFrameKind',
      _i13.LivePresenceJoin => 'LivePresenceJoin',
      _i14.LiveSubscription => 'LiveSubscription',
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
      case _i3.LiveCommandReceipt():
        return 'LiveCommandReceipt';
      case _i4.LiveCommandReceiptRecord():
        return 'LiveCommandReceiptRecord';
      case _i5.LiveCommandRequest():
        return 'LiveCommandRequest';
      case _i6.LiveDurableEvent():
        return 'LiveDurableEvent';
      case _i7.LiveEvent():
        return 'LiveEvent';
      case _i8.LiveFrame():
        return 'LiveFrame';
      case _i9.LiveFrameKind():
        return 'LiveFrameKind';
      case _i10.LiveParticipant():
        return 'LiveParticipant';
      case _i11.LivePresenceFrame():
        return 'LivePresenceFrame';
      case _i12.LivePresenceFrameKind():
        return 'LivePresenceFrameKind';
      case _i13.LivePresenceJoin():
        return 'LivePresenceJoin';
      case _i14.LiveSubscription():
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
    if (dataClassName == 'LiveCommandReceipt') {
      return deserialize<_i3.LiveCommandReceipt>(data['data']);
    }
    if (dataClassName == 'LiveCommandReceiptRecord') {
      return deserialize<_i4.LiveCommandReceiptRecord>(data['data']);
    }
    if (dataClassName == 'LiveCommandRequest') {
      return deserialize<_i5.LiveCommandRequest>(data['data']);
    }
    if (dataClassName == 'LiveDurableEvent') {
      return deserialize<_i6.LiveDurableEvent>(data['data']);
    }
    if (dataClassName == 'LiveEvent') {
      return deserialize<_i7.LiveEvent>(data['data']);
    }
    if (dataClassName == 'LiveFrame') {
      return deserialize<_i8.LiveFrame>(data['data']);
    }
    if (dataClassName == 'LiveFrameKind') {
      return deserialize<_i9.LiveFrameKind>(data['data']);
    }
    if (dataClassName == 'LiveParticipant') {
      return deserialize<_i10.LiveParticipant>(data['data']);
    }
    if (dataClassName == 'LivePresenceFrame') {
      return deserialize<_i11.LivePresenceFrame>(data['data']);
    }
    if (dataClassName == 'LivePresenceFrameKind') {
      return deserialize<_i12.LivePresenceFrameKind>(data['data']);
    }
    if (dataClassName == 'LivePresenceJoin') {
      return deserialize<_i13.LivePresenceJoin>(data['data']);
    }
    if (dataClassName == 'LiveSubscription') {
      return deserialize<_i14.LiveSubscription>(data['data']);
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
