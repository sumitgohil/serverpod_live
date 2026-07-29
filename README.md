# Serverpod Live

Serverpod Live is a local-server collaboration module for Serverpod 3.4.11. It
provides durable typed channels, idempotent server-authoritative commands,
snapshot-backed collections, and ephemeral presence.

## Delivery contract

- Durable channel and collection events are ordered per channel and delivered
  **at least once**. Clients store their last contiguous cursor and drop repeats.
- Collection snapshots are paired with a cursor while the channel is locked;
  missed changes replay after that cursor. Retention gaps produce
  `resyncRequired` and force a fresh snapshot.
- Commands are idempotent by actor identity plus client command ID. Application
  mutation, durable event, and command receipt commit together; local fan-out
  occurs only after commit.
- Presence is ephemeral, heartbeat-driven, and has no replay guarantee.

This release runs on one Serverpod process. Redis fan-out, cross-instance
ordering, and cross-instance presence are intentionally not provided.

## Server setup

```dart
final live = LiveServer.initialize(
  pod,
  authorize: (session, channel) async => channel.startsWith('board:'),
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
