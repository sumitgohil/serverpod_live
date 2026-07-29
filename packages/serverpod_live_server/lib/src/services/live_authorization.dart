import 'package:serverpod/serverpod.dart';

/// Decides whether a session may subscribe to or receive events for a channel.
typedef LiveAuthorization =
    Future<bool> Function(Session session, String channel);
