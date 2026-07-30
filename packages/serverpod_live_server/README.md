# serverpod_live_server

The Serverpod Live server module supplies durable channels, idempotent
commands, snapshot-backed collections, and ephemeral presence.

```dart
final live = LiveServer.initialize(
  pod,
  authorize: (session, channel) async => channel.startsWith('board:'),
  deliveryMode: LiveDeliveryMode.redis,
);
```

Authorization is mandatory. `publish` persists an event and the host mutation
in one transaction. When publishing inside a command handler, return the event
in `LiveCommandResult.events`; the registry fans it out only after the command
receipt transaction commits.

Delivery is at-least-once and ordered per channel. Local mode is the default.
Redis mode uses Serverpod MessageCentral to deliver committed events and
presence updates between instances sharing PostgreSQL and Redis; replay from
PostgreSQL repairs missed Redis messages. Redis delivery happens asynchronously
after commit through `enqueueFanOut`; use `await fanOut` only when a host needs
broker-delivery confirmation. Each topic has a bounded queue and total delivery
deadline, with retries and an optional `onFanoutError` callback for final
failures. Remote presence updates are coalesced per participant (50 ms by
default), while joins and leaves remain immediate. A heartbeat always refreshes
local expiry before its remote update is queued; presence has no delivery
confirmation and converges through later heartbeats or expiry. See the
workspace [README](../../README.md) for deployment details and complete
examples.

Without a callback, the first final failure for each topic is written to stderr
without throwing into the host's zone. `reportUnhandledFailures: false` is an
explicit opt-out for hosts with their own reporting path.
