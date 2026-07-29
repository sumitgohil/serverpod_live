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

/// Persisted cursor allocator for one durable channel.
abstract class LiveChannelCursor implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _i1.UuidValue? id;

  String channel;

  int cursor;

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
