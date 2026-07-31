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
import '../canvas/canvas_shape.dart' as _i2;
import 'package:collaborative_canvas_server/src/generated/protocol.dart' as _i3;

abstract class CanvasSnapshot
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CanvasSnapshot._({
    required this.shapes,
    required this.cursor,
  });

  factory CanvasSnapshot({
    required List<_i2.CanvasShape> shapes,
    required int cursor,
  }) = _CanvasSnapshotImpl;

  factory CanvasSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return CanvasSnapshot(
      shapes: _i3.Protocol().deserialize<List<_i2.CanvasShape>>(
        jsonSerialization['shapes'],
      ),
      cursor: jsonSerialization['cursor'] as int,
    );
  }

  List<_i2.CanvasShape> shapes;

  int cursor;

  /// Returns a shallow copy of this [CanvasSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CanvasSnapshot copyWith({
    List<_i2.CanvasShape>? shapes,
    int? cursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CanvasSnapshot',
      'shapes': shapes.toJson(valueToJson: (v) => v.toJson()),
      'cursor': cursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CanvasSnapshot',
      'shapes': shapes.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'cursor': cursor,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _CanvasSnapshotImpl extends CanvasSnapshot {
  _CanvasSnapshotImpl({
    required List<_i2.CanvasShape> shapes,
    required int cursor,
  }) : super._(
         shapes: shapes,
         cursor: cursor,
       );

  /// Returns a shallow copy of this [CanvasSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CanvasSnapshot copyWith({
    List<_i2.CanvasShape>? shapes,
    int? cursor,
  }) {
    return CanvasSnapshot(
      shapes: shapes ?? this.shapes.map((e0) => e0.copyWith()).toList(),
      cursor: cursor ?? this.cursor,
    );
  }
}
