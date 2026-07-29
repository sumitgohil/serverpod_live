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

/// Requests participation in an ephemeral channel presence roster.
abstract class LivePresenceJoin
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LivePresenceJoin._({
    required this.channel,
    this.participantId,
    required this.displayName,
    this.metadataJson,
  });

  factory LivePresenceJoin({
    required String channel,
    String? participantId,
    required String displayName,
    String? metadataJson,
  }) = _LivePresenceJoinImpl;

  factory LivePresenceJoin.fromJson(Map<String, dynamic> jsonSerialization) {
    return LivePresenceJoin(
      channel: jsonSerialization['channel'] as String,
      participantId: jsonSerialization['participantId'] as String?,
      displayName: jsonSerialization['displayName'] as String,
      metadataJson: jsonSerialization['metadataJson'] as String?,
    );
  }

  String channel;

  String? participantId;

  String displayName;

  String? metadataJson;

  /// Returns a shallow copy of this [LivePresenceJoin]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LivePresenceJoin copyWith({
    String? channel,
    String? participantId,
    String? displayName,
    String? metadataJson,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LivePresenceJoin',
      'channel': channel,
      if (participantId != null) 'participantId': participantId,
      'displayName': displayName,
      if (metadataJson != null) 'metadataJson': metadataJson,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LivePresenceJoin',
      'channel': channel,
      if (participantId != null) 'participantId': participantId,
      'displayName': displayName,
      if (metadataJson != null) 'metadataJson': metadataJson,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LivePresenceJoinImpl extends LivePresenceJoin {
  _LivePresenceJoinImpl({
    required String channel,
    String? participantId,
    required String displayName,
    String? metadataJson,
  }) : super._(
         channel: channel,
         participantId: participantId,
         displayName: displayName,
         metadataJson: metadataJson,
       );

  /// Returns a shallow copy of this [LivePresenceJoin]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LivePresenceJoin copyWith({
    String? channel,
    Object? participantId = _Undefined,
    String? displayName,
    Object? metadataJson = _Undefined,
  }) {
    return LivePresenceJoin(
      channel: channel ?? this.channel,
      participantId: participantId is String?
          ? participantId
          : this.participantId,
      displayName: displayName ?? this.displayName,
      metadataJson: metadataJson is String? ? metadataJson : this.metadataJson,
    );
  }
}
