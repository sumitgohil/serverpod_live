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

/// The durable outcome of a client command.
abstract class LiveCommandReceipt
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LiveCommandReceipt._({
    required this.commandId,
    required this.accepted,
    this.message,
    this.eventCursor,
  });

  factory LiveCommandReceipt({
    required _i1.UuidValue commandId,
    required bool accepted,
    String? message,
    int? eventCursor,
  }) = _LiveCommandReceiptImpl;

  factory LiveCommandReceipt.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveCommandReceipt(
      commandId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['commandId'],
      ),
      accepted: _i1.BoolJsonExtension.fromJson(jsonSerialization['accepted']),
      message: jsonSerialization['message'] as String?,
      eventCursor: jsonSerialization['eventCursor'] as int?,
    );
  }

  _i1.UuidValue commandId;

  bool accepted;

  String? message;

  int? eventCursor;

  /// Returns a shallow copy of this [LiveCommandReceipt]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveCommandReceipt copyWith({
    _i1.UuidValue? commandId,
    bool? accepted,
    String? message,
    int? eventCursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveCommandReceipt',
      'commandId': commandId.toJson(),
      'accepted': accepted,
      if (message != null) 'message': message,
      if (eventCursor != null) 'eventCursor': eventCursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveCommandReceipt',
      'commandId': commandId.toJson(),
      'accepted': accepted,
      if (message != null) 'message': message,
      if (eventCursor != null) 'eventCursor': eventCursor,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveCommandReceiptImpl extends LiveCommandReceipt {
  _LiveCommandReceiptImpl({
    required _i1.UuidValue commandId,
    required bool accepted,
    String? message,
    int? eventCursor,
  }) : super._(
         commandId: commandId,
         accepted: accepted,
         message: message,
         eventCursor: eventCursor,
       );

  /// Returns a shallow copy of this [LiveCommandReceipt]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveCommandReceipt copyWith({
    _i1.UuidValue? commandId,
    bool? accepted,
    Object? message = _Undefined,
    Object? eventCursor = _Undefined,
  }) {
    return LiveCommandReceipt(
      commandId: commandId ?? this.commandId,
      accepted: accepted ?? this.accepted,
      message: message is String? ? message : this.message,
      eventCursor: eventCursor is int? ? eventCursor : this.eventCursor,
    );
  }
}
