Serverpod Live repository guidance

This repository owns Serverpod Live, an independent Serverpod module. Theofficial serverpod/serverpod repository is read-only reference material forarchitecture, naming, Dart style, and testing patterns. Do not edit, fork,vendor, or prepare changes for the upstream repository unless the userexplicitly changes the project scope.

Product boundary

Serverpod Live adds reliable real-time application semantics above Serverpod'sstreaming transport. Keep these concepts explicit:

channels and typed events;

authorization for subscribe and publish operations;

connection recovery and resubscription;

durable cursors and missed-event replay;

event identity, ordering scope, and deduplication;

ephemeral presence with heartbeat and expiry;

backpressure, retention, and slow-consumer behavior;

local delivery and optional multi-server delivery.

Do not describe WebSocket connectivity alone as reliable delivery.

Package boundaries

Prefer a workspace with these packages:

packages/
├── serverpod_live_server/   # storage, services, endpoints, fan-out
├── serverpod_live_client/   # headless Dart state machine and public models
└── serverpod_live_flutter/  # Flutter lifecycle and connectivity integration

Keep server business logic in services; endpoints authenticate, validate,delegate, and return typed protocol values.

Keep the Dart client independent of Flutter and any state-management library.

Keep widgets, app lifecycle, and platform connectivity in the Flutter package.

Put implementation details under lib/src/ and export a deliberate public API.

Avoid dependencies on Serverpod internals when a public API is available.

Server and data conventions

Accept Session explicitly in server operations.

Accept Transaction? where an operation may participate in a caller-ownedtransaction, and pass it to every generated repository call.

Use DatabaseUtil.runInTransactionOrSavepoint for reusable atomic operations.

Prefer generated model repositories to raw SQL.

Prefix database tables with serverpod_live_.

Separate persisted records from public event DTOs when storage metadatashould not cross the wire.

Keep authorization policy configurable by the consuming application.

Treat local MessageCentral delivery and Redis-backed global delivery asdistinct deployment modes.

For durable publishing, commit the event record and any application mutation inone transaction where possible. Fan-out must not make an uncommitted eventobservable. Make retry and idempotency behavior explicit.

Real-time protocol invariants

Give each durable event a stable identity and monotonic cursor within itsdocumented ordering scope.

Define delivery as at-most-once, at-least-once, or effectively-once at theclient boundary; do not imply exactly-once delivery.

Resume from the last acknowledged cursor after reconnect.

Make replay followed by live subscription race-free.

Deduplicate replayed or retried events.

Reauthorize subscriptions after reconnect and define revocation behavior.

Expire presence after unclean disconnects; never rely only on socket-closenotification.

Cancel listeners, subscriptions, timers, and controllers on every exit path.

Models and generated code

Define Serverpod protocol and database models in .spy.yaml.

Use ### comments for generated model documentation.

Do not hand-edit generated Dart, endpoint bindings, protocol descriptions, ormigration definitions. Change the source, regenerate, and review the diff.

Add /// documentation to exported Dart APIs, including exceptions,ownership, lifecycle, and cleanup.

Treat endpoint signature, serialization, enum, and nullability changes aspublic compatibility decisions.

Dart style

Follow Effective Dart, dart format, and the analyzer configuration.

Prefer final, immutable values, const constructors, named parameters, andexplicit domain names.

Prefer typed models, exceptions, and callbacks over dynamic maps.

Keep comments for intent, invariants, races, and operational constraints.

Match neighboring code when a local convention is more specific.

Add a dependency only for a concrete need and verify its maintenance andlicense.

Testing expectations

Every behavior change needs coverage at the lowest layer that proves it:

plain Dart unit tests for cursor, ordering, deduplication, and state machines;

withServerpod tests for services, transactions, authorization, and storage;

real server/client integration tests for WebSockets and generated protocol;

Redis integration tests for cross-server fan-out, plus no-Redis behavior;

Flutter tests for pause, resume, connectivity, disposal, and resubscription.

For real-time behavior, cover reconnect with missed events, replay/livehandoff, duplicate delivery, authorization revocation, presence expiry, slowconsumers, cancellation, and resource cleanup. Avoid arbitrary sleeps; usecompleters, stream matchers, fake clocks, or observable synchronization.Register teardown immediately after acquiring a resource.

Run focused checks first:

dart format <changed paths>
dart analyze --fatal-infos <target package>
dart test <target test file>

Run Flutter checks from Flutter packages and integration suites when transport,database, Redis, generated clients, or lifecycle behavior is involved. Reportwhich checks ran and never claim an unrun suite passes.

Decision rule

When official Serverpod source and this repository differ:

Use the consuming Serverpod version's public API as the compatibility source.

Use official source only to understand conventions and behavior.

Keep Serverpod Live's product decisions and implementation in this repository.

Record intentional deviations in code documentation or an architecturedecision when they affect users.
