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

/// Requests durable events for a channel after a previously applied cursor.
abstract class LiveSubscription
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LiveSubscription._({
    required this.channel,
    required this.afterCursor,
  });

  factory LiveSubscription({
    required String channel,
    required int afterCursor,
  }) = _LiveSubscriptionImpl;

  factory LiveSubscription.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiveSubscription(
      channel: jsonSerialization['channel'] as String,
      afterCursor: jsonSerialization['afterCursor'] as int,
    );
  }

  /// The application-defined channel name.
  String channel;

  /// The last cursor applied by the client. Zero requests all retained events.
  int afterCursor;

  /// Returns a shallow copy of this [LiveSubscription]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LiveSubscription copyWith({
    String? channel,
    int? afterCursor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'serverpod_live.LiveSubscription',
      'channel': channel,
      'afterCursor': afterCursor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'serverpod_live.LiveSubscription',
      'channel': channel,
      'afterCursor': afterCursor,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _LiveSubscriptionImpl extends LiveSubscription {
  _LiveSubscriptionImpl({
    required String channel,
    required int afterCursor,
  }) : super._(
         channel: channel,
         afterCursor: afterCursor,
       );

  /// Returns a shallow copy of this [LiveSubscription]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LiveSubscription copyWith({
    String? channel,
    int? afterCursor,
  }) {
    return LiveSubscription(
      channel: channel ?? this.channel,
      afterCursor: afterCursor ?? this.afterCursor,
    );
  }
}
