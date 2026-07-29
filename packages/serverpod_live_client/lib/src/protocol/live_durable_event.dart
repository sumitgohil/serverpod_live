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

/// Internal durable event record. Storage metadata is not sent to clients.
abstract class LiveDurableEvent implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _i1.UuidValue? id;

  String channel;

  int cursor;

  String eventType;

  String payloadJson;

  DateTime createdAt;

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
