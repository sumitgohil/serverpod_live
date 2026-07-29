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
import '../endpoints/live_endpoint.dart' as _i2;
import 'package:serverpod_live_server/src/generated/live_command_request.dart'
    as _i3;
import 'package:serverpod_live_server/src/generated/live_presence_join.dart'
    as _i4;
import 'package:serverpod_live_server/src/generated/live_subscription.dart'
    as _i5;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'live': _i2.LiveEndpoint()
        ..initialize(
          server,
          'live',
          'serverpod_live',
        ),
    };
    connectors['live'] = _i1.EndpointConnector(
      name: 'live',
      endpoint: endpoints['live']!,
      methodConnectors: {
        'command': _i1.MethodConnector(
          name: 'command',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i3.LiveCommandRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['live'] as _i2.LiveEndpoint).command(
                session,
                params['request'],
              ),
        ),
        'heartbeatPresence': _i1.MethodConnector(
          name: 'heartbeatPresence',
          params: {
            'join': _i1.ParameterDescription(
              name: 'join',
              type: _i1.getType<_i4.LivePresenceJoin>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['live'] as _i2.LiveEndpoint).heartbeatPresence(
                    session,
                    params['join'],
                  ),
        ),
        'subscribe': _i1.MethodStreamConnector(
          name: 'subscribe',
          params: {
            'subscription': _i1.ParameterDescription(
              name: 'subscription',
              type: _i1.getType<_i5.LiveSubscription>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['live'] as _i2.LiveEndpoint).subscribe(
                session,
                params['subscription'],
              ),
        ),
        'joinPresence': _i1.MethodStreamConnector(
          name: 'joinPresence',
          params: {
            'join': _i1.ParameterDescription(
              name: 'join',
              type: _i1.getType<_i4.LivePresenceJoin>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['live'] as _i2.LiveEndpoint).joinPresence(
                session,
                params['join'],
              ),
        ),
      },
    );
  }
}
