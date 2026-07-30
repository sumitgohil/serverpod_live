# Serverpod Live

Serverpod Live is a collaboration module for Serverpod 3.4.11. It provides
durable typed channels, idempotent server-authoritative commands,
snapshot-backed collections, and ephemeral presence.

## Packages

- [`serverpod_live_server`](packages/serverpod_live_server) provides the
  Serverpod module, durable storage, commands, and presence services.
- [`serverpod_live_client`](packages/serverpod_live_client) provides headless
  Dart channels, collections, commands, and presence APIs.
- [`serverpod_live_flutter`](packages/serverpod_live_flutter) adds Flutter
  lifecycle management without a state-management dependency.

For a hosted application, add the server package to the Serverpod host and the
client package to the Dart or Flutter client. Flutter applications can also add
the lifecycle package:

```yaml
dependencies:
  serverpod_live_client: ^0.1.0
  serverpod_live_flutter: ^0.1.0
```

The Serverpod host adds:

```yaml
dependencies:
  serverpod_live_server: ^0.1.0
```

The first public release is `0.1.0`. See each package README for focused
installation and usage guidance.

## Delivery contract

- Durable channel and collection events are ordered per channel and delivered
  **at least once**. Clients store their last contiguous cursor and drop repeats.
- Collection snapshots are paired with a cursor while the channel is locked;
  missed changes replay after that cursor. Retention gaps produce
  `resyncRequired` and force a fresh snapshot.
- Commands are idempotent by actor identity plus client command ID. Application
  mutation, durable event, and command receipt commit together; fan-out occurs
  only after commit.
- Presence is ephemeral, heartbeat-driven, and has no replay guarantee.

`LiveDeliveryMode.local` is the default for one Serverpod process.
`LiveDeliveryMode.redis` uses Serverpod's Redis-backed MessageCentral to fan
out committed events and presence updates across server processes. PostgreSQL
remains the durable source of truth: a client that misses Redis delivery
replays from its saved cursor after reconnecting.

## Server setup

```dart
final live = LiveServer.initialize(
  pod,
  authorize: (session, channel) async => channel.startsWith('board:'),
  deliveryMode: LiveDeliveryMode.redis,
);

live.commands.register(
  commandType: 'board.addCard',
  authorize: (session, request) async => request.channel == 'board:demo',
  handle: (session, request, transaction) async {
    final event = await live.publish(
      session,
      channel: 'board:demo:cards',
      eventType: 'board.cards',
      payloadJson: request.payloadJson,
      transaction: transaction,
      mutate: (tx) async {
        // Persist application state using tx.
      },
    );
    return LiveCommandResult.accepted(eventCursor: event.cursor, events: [event]);
  },
);
```

When publishing inside a command transaction, return the emitted event in
`LiveCommandResult.events`; this defers local fan-out until commit.

## Multi-server deployment

Enable Redis in each Serverpod environment and point every server instance at
the same PostgreSQL database and Redis deployment:

```yaml
redis:
  enabled: true
  host: redis.internal
  port: 6379
```

Use `LiveDeliveryMode.redis` only when Redis is enabled. Redis fan-out is best
effort and asynchronous: `publish` and commands use `enqueueFanOut` after the
durable commit and never wait for Redis. `fanOut` is available when trusted
server code deliberately needs to await broker delivery. Each topic has a
bounded queue, a total delivery deadline (including retries and queue wait),
and a per-attempt publication timeout. Set `onFanoutError` to record a final
delivery failure. An unavailable or missed Redis message is repaired by durable
replay.
Channel cursors remain globally ordered through PostgreSQL transactions, with
bounded retries for transient cross-instance contention. Presence is soft
state: remote rosters converge through join/heartbeat updates and expire when
heartbeats stop. Repeated remote updates for one participant are coalesced to
their latest state over a configurable 50 ms window; joins and leaves remain
immediate. This keeps high-frequency metadata or heartbeat traffic from
rebroadcasting every intermediate update to local subscribers. A heartbeat
refreshes the local expiry immediately, then queues its remote presence update;
presence never provides delivery confirmation and is repaired by the next
heartbeat or expiry.

```dart
final live = LiveServer.initialize(
  pod,
  authorize: authorize,
  deliveryMode: LiveDeliveryMode.redis,
  onFanoutError: (error, stackTrace) {
    // Send this to your application's error reporting service.
  },
);
```

Without `onFanoutError`, Serverpod Live writes the first final failure for each
topic to stderr and continues serving durable traffic. Set
`LiveRedisFanoutConfig(reportUnhandledFailures: false)` only when another
operational signal is already in place.

When manually publishing from an application-owned transaction, use
`live.enqueueFanOut(event, session: session)` after commit for the normal
non-blocking path. Use `await live.fanOut(event, session: session)` only when
the host explicitly needs the broker-delivery result.

## Continuous verification

GitHub Actions provisions the same PostgreSQL and Redis services used by the
integration suite, then runs formatting, fatal-info analysis, all server tests
(including Redis fan-out), the Dart-client suite, and the Flutter-package suite
for every push and pull request. A macOS/Windows/Linux matrix also runs the
non-integration server, Dart-client, and Flutter checks. To reproduce the Linux
integration service setup locally:

```sh
docker compose -f packages/serverpod_live_server/docker-compose.yaml up -d --wait
```

The 100,000-update presence coalescing stress suite is tagged `stress` and runs
weekly or on demand, rather than on every pull request:

```sh
cd packages/serverpod_live_server
dart test --tags stress
```

## Client and Flutter usage

```dart
final live = LiveClient(Caller(serverpodClient));
final channel = live.channel<CardMoved>(name: 'board:demo', codec: cardMovedCodec);
channel.events.listen((event) => applyMove(event.value));
channel.resume();

await live.command(
  channel: 'board:demo',
  codec: addCardCodec,
  command: const AddCard('Design review'),
  anonymousParticipantId: 'browser-42',
);
```

Collections load an application snapshot carrying its cursor, then subscribe
from that cursor. `LiveChannelLifecycle` can manage channels, collections, and
presence when Flutter backgrounds:

```dart
final lifecycle = LiveChannelLifecycle()
  ..registerCollection(cards)
  ..registerPresence(presence);
await lifecycle.dispose();
```

See `example/collaborative_board` for the dual-client recovery demonstration.
