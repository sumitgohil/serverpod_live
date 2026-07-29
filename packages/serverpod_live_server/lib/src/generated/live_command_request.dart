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

/// A client-originated request handled by a trusted server command handler.
abstract class LiveCommandRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LiveCommandRequest._({
    required this.commandId,
    required this.commandType,
    required this.channel,
    required this.payloadJson,
    this.anonymousParticipantId,
  });

  factory LiveCommandRequest({
    required _i1.UuidValue commandId,
    required String commandType,
    required String channel,
    required String payloadJson,
    String? anonymousParticipantId,
  }) = _LiveCommandRequestImpl;

  factory LiveCommandRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveCommandRequest(
      commandId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['commandId'],
      ),
      commandType: jsonSerialization['commandType'] as String,
      channel: jsonSerialization['channel'] as String,
      payloadJson: jsonSerialization['payloadJson'] as String,
      anonymousParticipantId:
          jsonSerialization['anonymousParticipantId'] as String?,
    );
  }

  /// Client-generated id used to make command retries idempotent.
  _i1.UuidValue commandId;

  /// Registered command name.
  String commandType;

  /// Target application channel.
  String channel;

  /// JSON encoded command payload.
  String payloadJson;

  /// Required stable identity for anonymous command callers.
  String? anonymousParticipantId;

  /// Returns a shallow copy of this [LiveCommandRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveCommandRequest copyWith({
    _i1.UuidValue? commandId,
    String? commandType,
    String? channel,
    String? payloadJson,
    String? anonymousParticipantId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveCommandRequest',
      'commandId': commandId.toJson(),
      'commandType': commandType,
      'channel': channel,
      'payloadJson': payloadJson,
      if (anonymousParticipantId != null)
        'anonymousParticipantId': anonymousParticipantId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveCommandRequest',
      'commandId': commandId.toJson(),
      'commandType': commandType,
      'channel': channel,
      'payloadJson': payloadJson,
      if (anonymousParticipantId != null)
        'anonymousParticipantId': anonymousParticipantId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveCommandRequestImpl extends LiveCommandRequest {
  _LiveCommandRequestImpl({
    required _i1.UuidValue commandId,
    required String commandType,
    required String channel,
    required String payloadJson,
    String? anonymousParticipantId,
  }) : super._(
         commandId: commandId,
         commandType: commandType,
         channel: channel,
         payloadJson: payloadJson,
         anonymousParticipantId: anonymousParticipantId,
       );

  /// Returns a shallow copy of this [LiveCommandRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveCommandRequest copyWith({
    _i1.UuidValue? commandId,
    String? commandType,
    String? channel,
    String? payloadJson,
    Object? anonymousParticipantId = _Undefined,
  }) {
    return LiveCommandRequest(
      commandId: commandId ?? this.commandId,
      commandType: commandType ?? this.commandType,
      channel: channel ?? this.channel,
      payloadJson: payloadJson ?? this.payloadJson,
      anonymousParticipantId: anonymousParticipantId is String?
          ? anonymousParticipantId
          : this.anonymousParticipantId,
    );
  }
}
