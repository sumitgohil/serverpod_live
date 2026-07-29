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
import '../board/board_card.dart' as _i2;
import 'package:collaborative_board_server/src/generated/protocol.dart' as _i3;

/// Snapshot used to initialize or refresh a board view.
abstract class BoardSnapshot
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BoardSnapshot._({
    required this.cards,
    required this.cursor,
  });

  factory BoardSnapshot({
    required List<_i2.BoardCard> cards,
    required int cursor,
  }) = _BoardSnapshotImpl;

  factory BoardSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoardSnapshot(
      cards: _i3.Protocol().deserialize<List<_i2.BoardCard>>(
        jsonSerialization['cards'],
      ),
      cursor: jsonSerialization['cursor'] as int,
    );
  }

  List<_i2.BoardCard> cards;

  int cursor;

  /// Returns a shallow copy of this [BoardSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BoardSnapshot copyWith({
    List<_i2.BoardCard>? cards,
    int? cursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoardSnapshot',
      'cards': cards.toJson(valueToJson: (v) => v.toJson()),
      'cursor': cursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BoardSnapshot',
      'cards': cards.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'cursor': cursor,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _BoardSnapshotImpl extends BoardSnapshot {
  _BoardSnapshotImpl({
    required List<_i2.BoardCard> cards,
    required int cursor,
  }) : super._(
         cards: cards,
         cursor: cursor,
       );

  /// Returns a shallow copy of this [BoardSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BoardSnapshot copyWith({
    List<_i2.BoardCard>? cards,
    int? cursor,
  }) {
    return BoardSnapshot(
      cards: cards ?? this.cards.map((e0) => e0.copyWith()).toList(),
      cursor: cursor ?? this.cursor,
    );
  }
}
