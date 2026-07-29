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

/// Durable domain event emitted when the demo card is moved.
abstract class CardMoved
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CardMoved._({
    required this.cardId,
    required this.position,
  });

  factory CardMoved({
    required _i1.UuidValue cardId,
    required int position,
  }) = _CardMovedImpl;

  factory CardMoved.fromJson(Map<String, dynamic> jsonSerialization) {
    return CardMoved(
      cardId: _i1.UuidValueJsonExtension.fromJson(jsonSerialization['cardId']),
      position: jsonSerialization['position'] as int,
    );
  }

  _i1.UuidValue cardId;

  int position;

  /// Returns a shallow copy of this [CardMoved]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CardMoved copyWith({
    _i1.UuidValue? cardId,
    int? position,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CardMoved',
      'cardId': cardId.toJson(),
      'position': position,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CardMoved',
      'cardId': cardId.toJson(),
      'position': position,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _CardMovedImpl extends CardMoved {
  _CardMovedImpl({
    required _i1.UuidValue cardId,
    required int position,
  }) : super._(
         cardId: cardId,
         position: position,
       );

  /// Returns a shallow copy of this [CardMoved]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CardMoved copyWith({
    _i1.UuidValue? cardId,
    int? position,
  }) {
    return CardMoved(
      cardId: cardId ?? this.cardId,
      position: position ?? this.position,
    );
  }
}
