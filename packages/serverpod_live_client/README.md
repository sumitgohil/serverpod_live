# serverpod_live_client

Headless Dart APIs for Serverpod Live channels, commands, collections, and
presence. It has no Flutter dependency.

```dart
final live = LiveClient(Caller(serverpodClient));
final channel = live.channel<String>(
  name: 'board:demo',
  codec: noticeCodec,
);
channel.events.listen((event) => print(event.value));
channel.resume();
```

Channels retain their contiguous cursor, reconnect after loss, and drop
duplicate cursors. Collections reload their authoritative snapshot when
retention produces `resyncRequired`. Commands are server-authoritative and
idempotent by client command ID; state changes only from durable events.

Presence is separate and ephemeral. The client delivery contract is unchanged
between local and Redis-backed server deployments: durable events remain
at-least-once and ordered per channel. See the workspace
[README](../../README.md) for setup and complete examples.
