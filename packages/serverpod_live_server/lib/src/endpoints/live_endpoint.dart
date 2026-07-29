import 'dart:async';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/live_server.dart';

/// Opens a durable, resumable subscription for one application channel.
class LiveEndpoint extends Endpoint {
  /// Streams retained events followed by committed local events.
  Stream<LiveFrame> subscribe(
    Session session,
    LiveSubscription subscription,
  ) {
    return LiveServer.instance.subscribe(session, subscription);
  }

  /// Submits a client command to a registered trusted server handler.
  Future<LiveCommandReceipt> command(
    Session session,
    LiveCommandRequest request,
  ) {
    return LiveServer.instance.executeCommand(session, request);
  }

  /// Streams ephemeral local channel presence.
  Stream<LivePresenceFrame> joinPresence(
    Session session,
    LivePresenceJoin join,
  ) => LiveServer.instance.joinPresence(session, join);

  /// Refreshes a participant heartbeat and metadata.
  Future<void> heartbeatPresence(Session session, LivePresenceJoin join) =>
      LiveServer.instance.heartbeatPresence(session, join);
}
