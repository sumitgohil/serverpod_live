## 0.2.0

- Added opt-in Redis-backed cross-instance fan-out for durable events and
  ephemeral presence.
- Added bounded retries for transient PostgreSQL cursor-allocation contention.
- Made Redis fan-out asynchronous, bounded, retried, and observable through a
  host-provided failure callback.
- Coalesced repeated remote presence updates per participant before local
  rebroadcast.
- Added explicit enqueue-versus-confirmed Redis fan-out APIs, a per-topic queue
  bound, and an end-to-end delivery deadline.

## 0.1.0

- Added durable typed channels, idempotent commands, resumable collections,
  and local ephemeral presence.
- Documented the local-server, at-least-once delivery boundary.
