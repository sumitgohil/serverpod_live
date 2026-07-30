# Serverpod Live: a simple getting-started guide

This guide explains how to add Serverpod Live to an app in everyday terms.

Think of it like this: your server keeps the official copy of the data. When
one person changes something, the server records that change and tells every
connected person. If someone briefly loses their connection, they receive the
changes they missed when they return.

The shared team-todos example uses exactly this pattern.

## What you need first

You need a Serverpod project with:

- a Serverpod server project;
- a Serverpod client project; and
- optionally, a Flutter app that uses that client.

This guide assumes Serverpod Live has been published on pub.dev. Replace the
versions below with the current compatible release.

## 1. Add the packages

Add the server package in your Serverpod server project's `pubspec.yaml`:

```yaml
dependencies:
  serverpod_live_server: ^1.0.0
```

Add the client package to the Dart or Flutter project that will receive live
updates:

```yaml
dependencies:
  serverpod_live_client: ^1.0.0
```

For a Flutter app, also add the Flutter helper package:

```yaml
dependencies:
  serverpod_live_flutter: ^1.0.0
```

Then fetch the packages:

```sh
dart pub get
```

Run `flutter pub get` instead when you are inside a Flutter project.

## 2. Choose names for what people share

A **channel** is just a named stream of related changes. Use a name that makes
the purpose obvious.

For a shared todo list, you might use:

```text
team:acme            # commands and presence for this team
team:acme:todos      # durable todo-list changes
```

People can only receive or change a channel if your server says they are
allowed. For a first local demo, you can allow one public demo channel. In a
real app, check whether the signed-in person belongs to that team.

## 3. Turn Serverpod Live on in the server

In the place where your Serverpod server is created, initialize Serverpod Live
before starting the server:

```dart
final pod = Serverpod(args, Protocol(), Endpoints());

final live = LiveServer.initialize(
  pod,
  authorize: (session, channel) async {
    // Replace this with your own team-membership check.
    return channel == 'team:acme' || channel == 'team:acme:todos';
  },
);
```

This is the front door. Every subscription is checked here, including after a
client reconnects.

## 4. Keep todos in your normal database model

Make a normal Serverpod database model for a todo. It can contain fields such
as:

- `id`
- `teamId`
- `title`
- `completed`
- `assignee`

Serverpod Live does not replace your database tables. It adds the reliable
message trail that lets clients keep their screens in sync.

## 5. Load the first screen as a snapshot

When someone opens the todo screen, the app first needs the current list. Make
an endpoint that loads todos and returns them together with a cursor:

```dart
Future<TodoSnapshot> loadTodos(Session session) async {
  final snapshot = await LiveServer.instance.snapshot(
    session,
    channel: 'team:acme:todos',
    read: (transaction) => Todo.db.find(
      session,
      where: (table) => table.teamId.equals('acme'),
      transaction: transaction,
    ),
  );

  return TodoSnapshot(todos: snapshot.value, cursor: snapshot.cursor);
}
```

The cursor is a bookmark. It tells the client exactly where to start listening
after it has received the first list, so it does not miss a change made at the
same moment.

## 6. Change a todo through a server command

Do not let the client write directly to the shared list. Instead, the client
sends a small request such as “mark todo 42 as complete.” The server validates
it, changes the database, and sends the matching live update.

Register a command handler:

```dart
live.commands.register(
  commandType: 'team.completeTodo',
  authorize: (session, request) async => request.channel == 'team:acme',
  handle: (session, request, transaction) async {
    // 1. Read and validate request.payloadJson.
    // 2. Find the todo and confirm this person may change it.
    // 3. Build the updated todo.
    // 4. Save it and append its live event together.
    final event = await live.publish(
      session,
      channel: 'team:acme:todos',
      eventType: 'team.todoChanged',
      payloadJson: '{...the updated todo...}',
      transaction: transaction,
      mutate: (tx) => Todo.db.updateRow(session, updatedTodo, transaction: tx),
    );

    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  },
);
```

The important idea is that the todo update and its live event are saved as one
unit. Clients never see an event for a change that failed to save.

## 7. Listen from the app

Create a `LiveClient` from your regular generated Serverpod client:

```dart
final live = LiveClient(Caller(client));
```

For a list, use a `LiveCollection`. Give it:

1. the durable channel name;
2. a small codec that turns JSON into your todo model; and
3. the endpoint that loads the snapshot and cursor.

```dart
final todos = live.collection<Todo>(
  channel: 'team:acme:todos',
  codec: todoCollectionCodec,
  loadSnapshot: () async {
    final snapshot = await client.todos.load();
    return LiveCollectionSnapshot(
      items: snapshot.todos,
      cursor: snapshot.cursor,
    );
  },
  itemId: (todo) => todo.id.toString(),
);

todos.changes.listen((items) {
  // Redraw your list with these items.
});

await todos.start();
```

The collection handles the ordinary difficult parts for you: reconnecting,
replaying missed changes in order, and ignoring repeated events.

## 8. Send a command from the app

Give every command a client-generated ID. `LiveClient.command` does this when
you use its normal API. If a network request is retried, the server recognizes
the ID and does not create the todo change twice.

```dart
await live.command(
  channel: 'team:acme',
  codec: completeTodoCodec,
  command: {'id': todo.id.toString(), 'completed': true},
  anonymousParticipantId: 'device-123', // Only for an anonymous demo.
);
```

Wait for the collection event to update the visible list. This means everyone
sees the same server-approved result.

## 9. Add “who is here” information (optional)

Presence is for temporary information such as “Maya and Noah are viewing this
board.” It is not stored forever and is separate from todo updates.

```dart
final presence = LivePresence(
  Caller(client),
  join: LivePresenceJoin(
    channel: 'team:acme',
    participantId: 'device-123',
    displayName: 'Maya',
  ),
);

presence.changes.listen((people) {
  // Show the people currently in this team.
});
presence.start();
```

For signed-in apps, use the authenticated user identity. The anonymous ID is
best kept to demos or carefully controlled guest access.

## 10. Flutter apps: handle background and foreground

Flutter apps can pause when the device goes into the background. Register live
objects with `LiveChannelLifecycle` so they pause, resume, and clean up safely:

```dart
final lifecycle = LiveChannelLifecycle()
  ..registerCollection(todos)
  ..registerPresence(presence);

// In your widget's dispose method:
await lifecycle.dispose();
```

## A simple way to test it

Open the app in two windows or two devices:

1. Open the same team in both clients.
2. Add a todo from the first client.
3. Confirm it appears in the second client.
4. Pause the second client's collection.
5. Change or add two more todos from the first client.
6. Resume the second client.
7. Confirm it catches up in order and both lists match.

The repository's [shared-team-todos example](../example/shared_team_todos/README.md)
contains a ready-made version of this workflow.

## What this first version promises

- Changes are ordered within a channel.
- A reconnecting client can replay retained changes.
- A repeated event does not get applied twice by the client.
- Commands are safe to retry.

For a multi-server deployment, enable Redis in every Serverpod configuration
and add `deliveryMode: LiveDeliveryMode.redis` to `LiveServer.initialize`.
All instances must share the same PostgreSQL database and Redis deployment.
Redis delivers updates quickly between instances; durable PostgreSQL replay
still recovers any message a client misses during reconnects.
