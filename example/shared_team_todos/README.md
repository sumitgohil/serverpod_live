# Shared team todos

`shared_team_todos` is a complete local collaboration example for Serverpod
Live. It runs two independent Serverpod clients, Maya and Noah, against one
persisted team task list.

The example demonstrates:

- durable, ordered task mutations for add, complete, assign, and delete;
- server-authoritative, idempotent commands;
- a snapshot paired with a collection cursor before subscribing;
- replay after pausing Noah's collection channel;
- ephemeral team presence; and
- visible connection state, cursor, recovered-event count, and command state.

## Run locally

From this directory:

```sh
cd shared_team_todos_server
docker compose up -d
dart bin/main.dart --apply-migrations
```

In another terminal:

```sh
cd shared_team_todos_flutter
flutter run -d macos --dart-define=SERVER_URL=http://localhost:8180
```

The example uses dedicated development ports: API `8180`, web `8182`,
PostgreSQL `8190`, and Redis `8191`. This keeps it independent from the
collaborative-board demo.

To see recovery, pause Noah, add tasks from Maya, then resume Noah. Noah's
cursor catches up and the recovered-event count increases while both panels
converge on the same task list.
