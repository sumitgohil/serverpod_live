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
import 'live_presence_frame_kind.dart' as _i2;
import 'live_participant.dart' as _i3;
import 'package:serverpod_live_server/src/generated/protocol.dart' as _i4;

/// A frame delivered by an ephemeral presence subscription.
abstract class LivePresenceFrame
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LivePresenceFrame._({
    required this.kind,
    this.participants,
    this.participant,
    this.message,
  });

  factory LivePresenceFrame({
    required _i2.LivePresenceFrameKind kind,
    List<_i3.LiveParticipant>? participants,
    _i3.LiveParticipant? participant,
    String? message,
  }) = _LivePresenceFrameImpl;

  factory LivePresenceFrame.fromJson(Map<String, dynamic> jsonSerialization) {
    return LivePresenceFrame(
      kind: _i2.LivePresenceFrameKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      participants: jsonSerialization['participants'] == null
          ? null
          : _i4.Protocol().deserialize<List<_i3.LiveParticipant>>(
              jsonSerialization['participants'],
            ),
      participant: jsonSerialization['participant'] == null
          ? null
          : _i4.Protocol().deserialize<_i3.LiveParticipant>(
              jsonSerialization['participant'],
            ),
      message: jsonSerialization['message'] as String?,
    );
  }

  _i2.LivePresenceFrameKind kind;

  List<_i3.LiveParticipant>? participants;

  _i3.LiveParticipant? participant;

  String? message;

  /// Returns a shallow copy of this [LivePresenceFrame]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LivePresenceFrame copyWith({
    _i2.LivePresenceFrameKind? kind,
    List<_i3.LiveParticipant>? participants,
    _i3.LiveParticipant? participant,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LivePresenceFrame',
      'kind': kind.toJson(),
      if (participants != null)
        'participants': participants?.toJson(valueToJson: (v) => v.toJson()),
      if (participant != null) 'participant': participant?.toJson(),
      if (message != null) 'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LivePresenceFrame',
      'kind': kind.toJson(),
      if (participants != null)
        'participants': participants?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
      if (participant != null) 'participant': participant?.toJsonForProtocol(),
      if (message != null) 'message': message,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LivePresenceFrameImpl extends LivePresenceFrame {
  _LivePresenceFrameImpl({
    required _i2.LivePresenceFrameKind kind,
    List<_i3.LiveParticipant>? participants,
    _i3.LiveParticipant? participant,
    String? message,
  }) : super._(
         kind: kind,
         participants: participants,
         participant: participant,
         message: message,
       );

  /// Returns a shallow copy of this [LivePresenceFrame]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LivePresenceFrame copyWith({
    _i2.LivePresenceFrameKind? kind,
    Object? participants = _Undefined,
    Object? participant = _Undefined,
    Object? message = _Undefined,
  }) {
    return LivePresenceFrame(
      kind: kind ?? this.kind,
      participants: participants is List<_i3.LiveParticipant>?
          ? participants
          : this.participants?.map((e0) => e0.copyWith()).toList(),
      participant: participant is _i3.LiveParticipant?
          ? participant
          : this.participant?.copyWith(),
      message: message is String? ? message : this.message,
    );
  }
}
