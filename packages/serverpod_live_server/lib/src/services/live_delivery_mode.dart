/// Selects how committed live updates reach connected subscribers.
enum LiveDeliveryMode {
  /// Delivers only to subscribers connected to this Serverpod process.
  local,

  /// Uses Serverpod MessageCentral backed by Redis to reach every process.
  ///
  /// Redis is an acceleration path, not the durable source of truth. Clients
  /// still recover missed updates by replaying persisted channel events.
  redis,
}
