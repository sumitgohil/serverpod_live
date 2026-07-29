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
import 'dart:async' as _i2;
import 'package:serverpod_live_client/src/protocol/live_frame.dart' as _i3;
import 'package:serverpod_live_client/src/protocol/live_subscription.dart'
    as _i4;
import 'package:serverpod_live_client/src/protocol/live_command_receipt.dart'
    as _i5;
import 'package:serverpod_live_client/src/protocol/live_command_request.dart'
    as _i6;
import 'package:serverpod_live_client/src/protocol/live_presence_frame.dart'
    as _i7;
import 'package:serverpod_live_client/src/protocol/live_presence_join.dart'
    as _i8;

/// Opens a durable, resumable subscription for one application channel.
/// {@category Endpoint}
class EndpointLive extends _i1.EndpointRef {
  EndpointLive(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'serverpod_live.live';

  /// Streams retained events followed by committed local events.
  _i2.Stream<_i3.LiveFrame> subscribe(
    _i4.LiveSubscription subscription,
  ) => caller
      .callStreamingServerEndpoint<_i2.Stream<_i3.LiveFrame>, _i3.LiveFrame>(
        'serverpod_live.live',
        'subscribe',
        {'subscription': subscription},
        {},
      );

  /// Submits a client command to a registered trusted server handler.
  _i2.Future<_i5.LiveCommandReceipt> command(_i6.LiveCommandRequest request) =>
      caller.callServerEndpoint<_i5.LiveCommandReceipt>(
        'serverpod_live.live',
        'command',
        {'request': request},
      );

  /// Streams ephemeral local channel presence.
  _i2.Stream<_i7.LivePresenceFrame> joinPresence(_i8.LivePresenceJoin join) =>
      caller.callStreamingServerEndpoint<
        _i2.Stream<_i7.LivePresenceFrame>,
        _i7.LivePresenceFrame
      >(
        'serverpod_live.live',
        'joinPresence',
        {'join': join},
        {},
      );

  /// Refreshes a participant heartbeat and metadata.
  _i2.Future<void> heartbeatPresence(_i8.LivePresenceJoin join) =>
      caller.callServerEndpoint<void>(
        'serverpod_live.live',
        'heartbeatPresence',
        {'join': join},
      );
}

class Caller extends _i1.ModuleEndpointCaller {
  Caller(_i1.ServerpodClientShared client) : super(client) {
    live = EndpointLive(this);
  }

  late final EndpointLive live;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {
    'serverpod_live.live': live,
  };
}
