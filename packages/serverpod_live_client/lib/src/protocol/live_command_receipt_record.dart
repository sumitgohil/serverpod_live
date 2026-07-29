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

/// Internal idempotency record for a client command.
abstract class LiveCommandReceiptRecord implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _i1.UuidValue? id;

  String actorKey;

  _i1.UuidValue commandId;

  bool accepted;

  String? message;

  int? eventCursor;

  DateTime createdAt;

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
