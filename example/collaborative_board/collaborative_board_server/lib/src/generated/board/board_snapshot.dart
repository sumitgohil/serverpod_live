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
    required this.card,
    required this.cursor,
  });

  factory BoardSnapshot({
    required _i2.BoardCard card,
    required int cursor,
  }) = _BoardSnapshotImpl;

  factory BoardSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoardSnapshot(
      card: _i3.Protocol().deserialize<_i2.BoardCard>(
        jsonSerialization['card'],
      ),
      cursor: jsonSerialization['cursor'] as int,
    );
  }

  _i2.BoardCard card;

  int cursor;

  /// Returns a shallow copy of this [BoardSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BoardSnapshot copyWith({
    _i2.BoardCard? card,
    int? cursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoardSnapshot',
      'card': card.toJson(),
      'cursor': cursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BoardSnapshot',
      'card': card.toJsonForProtocol(),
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
    required _i2.BoardCard card,
    required int cursor,
  }) : super._(
         card: card,
         cursor: cursor,
       );

  /// Returns a shallow copy of this [BoardSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BoardSnapshot copyWith({
    _i2.BoardCard? card,
    int? cursor,
  }) {
    return BoardSnapshot(
      card: card ?? this.card.copyWith(),
      cursor: cursor ?? this.cursor,
    );
  }
}
