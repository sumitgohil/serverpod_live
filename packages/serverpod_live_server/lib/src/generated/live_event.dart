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

/// A durable event delivered to a live channel subscriber.
abstract class LiveEvent
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LiveEvent._({
    required this.eventId,
    required this.channel,
    required this.cursor,
    required this.eventType,
    required this.payloadJson,
    required this.createdAt,
  });

  factory LiveEvent({
    required _i1.UuidValue eventId,
    required String channel,
    required int cursor,
    required String eventType,
    required String payloadJson,
    required DateTime createdAt,
  }) = _LiveEventImpl;

  factory LiveEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveEvent(
      eventId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['eventId'],
      ),
      channel: jsonSerialization['channel'] as String,
      cursor: jsonSerialization['cursor'] as int,
      eventType: jsonSerialization['eventType'] as String,
      payloadJson: jsonSerialization['payloadJson'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// Stable identity used for diagnostics and idempotency.
  _i1.UuidValue eventId;

  /// The channel in which ordering is guaranteed.
  String channel;

  /// Monotonically increasing cursor within [channel].
  int cursor;

  /// Application-defined event discriminator.
  String eventType;

  /// UTF-8 JSON encoded application payload.
  String payloadJson;

  /// Time at which the event was committed.
  DateTime createdAt;

  /// Returns a shallow copy of this [LiveEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveEvent copyWith({
    _i1.UuidValue? eventId,
    String? channel,
    int? cursor,
    String? eventType,
    String? payloadJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveEvent',
      'eventId': eventId.toJson(),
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
      '__className__': 'serverpod_live.LiveEvent',
      'eventId': eventId.toJson(),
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

class _LiveEventImpl extends LiveEvent {
  _LiveEventImpl({
    required _i1.UuidValue eventId,
    required String channel,
    required int cursor,
    required String eventType,
    required String payloadJson,
    required DateTime createdAt,
  }) : super._(
         eventId: eventId,
         channel: channel,
         cursor: cursor,
         eventType: eventType,
         payloadJson: payloadJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LiveEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveEvent copyWith({
    _i1.UuidValue? eventId,
    String? channel,
    int? cursor,
    String? eventType,
    String? payloadJson,
    DateTime? createdAt,
  }) {
    return LiveEvent(
      eventId: eventId ?? this.eventId,
      channel: channel ?? this.channel,
      cursor: cursor ?? this.cursor,
      eventType: eventType ?? this.eventType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
