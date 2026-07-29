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
import 'live_frame_kind.dart' as _i2;
import 'live_event.dart' as _i3;
import 'package:serverpod_live_server/src/generated/protocol.dart' as _i4;

/// A frame sent over a typed durable channel stream.
abstract class LiveFrame
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LiveFrame._({
    required this.kind,
    this.event,
    this.cursor,
    this.message,
  });

  factory LiveFrame({
    required _i2.LiveFrameKind kind,
    _i3.LiveEvent? event,
    int? cursor,
    String? message,
  }) = _LiveFrameImpl;

  factory LiveFrame.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveFrame(
      kind: _i2.LiveFrameKind.fromJson((jsonSerialization['kind'] as String)),
      event: jsonSerialization['event'] == null
          ? null
          : _i4.Protocol().deserialize<_i3.LiveEvent>(
              jsonSerialization['event'],
            ),
      cursor: jsonSerialization['cursor'] as int?,
      message: jsonSerialization['message'] as String?,
    );
  }

  /// Frame semantics.
  _i2.LiveFrameKind kind;

  /// Present only for [LiveFrameKind.event].
  _i3.LiveEvent? event;

  /// Cursor captured by a synchronized frame.
  int? cursor;

  /// Human-readable reason for terminal frames.
  String? message;

  /// Returns a shallow copy of this [LiveFrame]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveFrame copyWith({
    _i2.LiveFrameKind? kind,
    _i3.LiveEvent? event,
    int? cursor,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveFrame',
      'kind': kind.toJson(),
      if (event != null) 'event': event?.toJson(),
      if (cursor != null) 'cursor': cursor,
      if (message != null) 'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveFrame',
      'kind': kind.toJson(),
      if (event != null) 'event': event?.toJsonForProtocol(),
      if (cursor != null) 'cursor': cursor,
      if (message != null) 'message': message,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiveFrameImpl extends LiveFrame {
  _LiveFrameImpl({
    required _i2.LiveFrameKind kind,
    _i3.LiveEvent? event,
    int? cursor,
    String? message,
  }) : super._(
         kind: kind,
         event: event,
         cursor: cursor,
         message: message,
       );

  /// Returns a shallow copy of this [LiveFrame]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveFrame copyWith({
    _i2.LiveFrameKind? kind,
    Object? event = _Undefined,
    Object? cursor = _Undefined,
    Object? message = _Undefined,
  }) {
    return LiveFrame(
      kind: kind ?? this.kind,
      event: event is _i3.LiveEvent? ? event : this.event?.copyWith(),
      cursor: cursor is int? ? cursor : this.cursor,
      message: message is String? ? message : this.message,
    );
  }
}
