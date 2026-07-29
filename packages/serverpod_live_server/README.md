# serverpod_live_server

The Serverpod Live server module supplies local durable channels, idempotent
commands, snapshot-backed collections, and ephemeral presence.

```dart
final live = LiveServer.initialize(
  pod,
  authorize: (session, channel) async => channel.startsWith('board:'),
);
```

Authorization is mandatory. `publish` persists an event and the host mutation
in one transaction. When publishing inside a command handler, return the event
in `LiveCommandResult.events`; the registry fans it out only after the command
receipt transaction commits.

Delivery is local-server, at-least-once, and ordered per channel. Redis
fan-out and cross-instance guarantees are outside this release. See the
workspace [README](../../README.md) for complete client and collection examples.
