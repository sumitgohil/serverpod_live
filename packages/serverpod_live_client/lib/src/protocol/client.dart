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
