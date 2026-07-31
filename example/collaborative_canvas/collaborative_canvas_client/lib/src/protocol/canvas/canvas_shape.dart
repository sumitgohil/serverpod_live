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

/// A persisted canvas shape in the collaborative canvas.
abstract class CanvasShape implements _i1.SerializableModel {
  CanvasShape._({
    this.id,
    required this.canvasId,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.color,
    this.strokePointsJson,
    required this.position,
  });

  factory CanvasShape({
    _i1.UuidValue? id,
    required String canvasId,
    required String type,
    required double x,
    required double y,
    required double width,
    required double height,
    required int color,
    String? strokePointsJson,
    required int position,
  }) = _CanvasShapeImpl;

  factory CanvasShape.fromJson(Map<String, dynamic> jsonSerialization) {
    return CanvasShape(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      canvasId: jsonSerialization['canvasId'] as String,
      type: jsonSerialization['type'] as String,
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
      width: (jsonSerialization['width'] as num).toDouble(),
      height: (jsonSerialization['height'] as num).toDouble(),
      color: jsonSerialization['color'] as int,
      strokePointsJson: jsonSerialization['strokePointsJson'] as String?,
      position: jsonSerialization['position'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _i1.UuidValue? id;

  String canvasId;

  String type;

  double x;

  double y;

  double width;

  double height;

  int color;

  String? strokePointsJson;

  int position;

  /// Returns a shallow copy of this [CanvasShape]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CanvasShape copyWith({
    _i1.UuidValue? id,
    String? canvasId,
    String? type,
    double? x,
    double? y,
    double? width,
    double? height,
    int? color,
    String? strokePointsJson,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CanvasShape',
      if (id != null) 'id': id?.toJson(),
      'canvasId': canvasId,
      'type': type,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'color': color,
      if (strokePointsJson != null) 'strokePointsJson': strokePointsJson,
      'position': position,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CanvasShapeImpl extends CanvasShape {
  _CanvasShapeImpl({
    _i1.UuidValue? id,
    required String canvasId,
    required String type,
    required double x,
    required double y,
    required double width,
    required double height,
    required int color,
    String? strokePointsJson,
    required int position,
  }) : super._(
         id: id,
         canvasId: canvasId,
         type: type,
         x: x,
         y: y,
         width: width,
         height: height,
         color: color,
         strokePointsJson: strokePointsJson,
         position: position,
       );

  /// Returns a shallow copy of this [CanvasShape]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CanvasShape copyWith({
    Object? id = _Undefined,
    String? canvasId,
    String? type,
    double? x,
    double? y,
    double? width,
    double? height,
    int? color,
    Object? strokePointsJson = _Undefined,
    int? position,
  }) {
    return CanvasShape(
      id: id is _i1.UuidValue? ? id : this.id,
      canvasId: canvasId ?? this.canvasId,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      color: color ?? this.color,
      strokePointsJson: strokePointsJson is String?
          ? strokePointsJson
          : this.strokePointsJson,
      position: position ?? this.position,
    );
  }
}
