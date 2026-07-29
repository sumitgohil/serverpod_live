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

/// A currently present channel participant.
abstract class LiveParticipant
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LiveParticipant._({
    required this.id,
    required this.displayName,
    this.metadataJson,
    required this.expiresAt,
  });

  factory LiveParticipant({
    required String id,
    required String displayName,
    String? metadataJson,
    required DateTime expiresAt,
  }) = _LiveParticipantImpl;

  factory LiveParticipant.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveParticipant(
      id: jsonSerialization['id'] as String,
      displayName: jsonSerialization['displayName'] as String,
      metadataJson: jsonSerialization['metadataJson'] as String?,
      expiresAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
    );
  }

  String id;

  String displayName;

  String? metadataJson;

  DateTime expiresAt;

  /// Returns a shallow copy of this [LiveParticipant]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveParticipant copyWith({
    String? id,
    String? displayName,
    String? metadataJson,
    DateTime? expiresAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveParticipant',
      'id': id,
      'displayName': displayName,
      if (metadataJson != null) 'metadataJson': metadataJson,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveParticipant',
      'id': id,
      'displayName': displayName,
      if (metadataJson != null) 'metadataJson': metadataJson,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveParticipantImpl extends LiveParticipant {
  _LiveParticipantImpl({
    required String id,
    required String displayName,
    String? metadataJson,
    required DateTime expiresAt,
  }) : super._(
         id: id,
         displayName: displayName,
         metadataJson: metadataJson,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [LiveParticipant]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveParticipant copyWith({
    String? id,
    String? displayName,
    Object? metadataJson = _Undefined,
    DateTime? expiresAt,
  }) {
    return LiveParticipant(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      metadataJson: metadataJson is String? ? metadataJson : this.metadataJson,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
