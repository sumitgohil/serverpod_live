# serverpod_live_flutter

Flutter lifecycle support for `serverpod_live_client`, with no state-management
dependency.

```dart
final lifecycle = LiveChannelLifecycle()
  ..register(channel)
  ..registerCollection(cards)
  ..registerPresence(presence);

@override
void dispose() {
  unawaited(lifecycle.dispose());
  super.dispose();
}
```

The lifecycle owner pauses registered resources in the background and resumes
them on foregrounding. Collections recover from their saved cursor; presence
is ephemeral and rejoins with its configured identity.

Serverpod Live provides at-least-once delivery with per-channel ordering. The
server can use either local or Redis-backed cross-instance fan-out; Flutter
lifecycle behavior is identical in both deployments. See the workspace
[README](../../README.md) for the full contract and setup.
