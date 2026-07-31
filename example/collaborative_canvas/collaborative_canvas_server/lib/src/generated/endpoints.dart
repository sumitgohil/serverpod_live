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
import '../canvas/canvas_endpoint.dart' as _i2;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i3;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i4;
import 'package:serverpod_live_server/serverpod_live_server.dart' as _i5;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'canvas': _i2.CanvasEndpoint()
        ..initialize(
          server,
          'canvas',
          null,
        ),
    };
    connectors['canvas'] = _i1.EndpointConnector(
      name: 'canvas',
      endpoint: endpoints['canvas']!,
      methodConnectors: {
        'load': _i1.MethodConnector(
          name: 'load',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['canvas'] as _i2.CanvasEndpoint).load(session),
        ),
      },
    );
    modules['serverpod_auth_core'] = _i3.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_idp'] = _i4.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_live'] = _i5.Endpoints()..initializeEndpoints(server);
  }
}
