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

/// A persisted card in the public recovery demonstration board.
abstract class BoardCard implements _i1.SerializableModel {
  BoardCard._({
    this.id,
    required this.board,
    String? title,
    required this.position,
  }) : title = title ?? 'Untitled';

  factory BoardCard({
    _i1.UuidValue? id,
    required String board,
    String? title,
    required int position,
  }) = _BoardCardImpl;

  factory BoardCard.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoardCard(
      id: jsonSerialization['id'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      board: jsonSerialization['board'] as String,
      title: jsonSerialization['title'] as String?,
      position: jsonSerialization['position'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _i1.UuidValue? id;

  String board;

  String title;

  int position;

  /// Returns a shallow copy of this [BoardCard]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BoardCard copyWith({
    _i1.UuidValue? id,
    String? board,
    String? title,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoardCard',
      if (id != null) 'id': id?.toJson(),
      'board': board,
      'title': title,
      'position': position,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BoardCardImpl extends BoardCard {
  _BoardCardImpl({
    _i1.UuidValue? id,
    required String board,
    String? title,
    required int position,
  }) : super._(
         id: id,
         board: board,
         title: title,
         position: position,
       );

  /// Returns a shallow copy of this [BoardCard]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BoardCard copyWith({
    Object? id = _Undefined,
    String? board,
    String? title,
    int? position,
  }) {
    return BoardCard(
      id: id is _i1.UuidValue? ? id : this.id,
      board: board ?? this.board,
      title: title ?? this.title,
      position: position ?? this.position,
    );
  }
}
