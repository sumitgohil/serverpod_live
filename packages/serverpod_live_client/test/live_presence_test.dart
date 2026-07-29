import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'heartbeats, pauses, resumes, and disposes ephemeral presence',
    () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      var opens = 0;
      var heartbeats = 0;
      final presence = LivePresence.withTransport(
        join: LivePresenceJoin(
          channel: 'board:demo',
          participantId: 'anonymous-a',
          displayName: 'Client A',
        ),
        open: (_) {
          opens++;
          return frames.stream;
        },
        heartbeat: (_) async => heartbeats++,
        heartbeatInterval: const Duration(seconds: 10),
      );
      final rosters = <List<LiveParticipant>>[];
      final changes = presence.changes.listen(rosters.add);

      fakeAsync((async) {
        presence.start();
        frames.add(
          LivePresenceFrame(
            kind: LivePresenceFrameKind.snapshot,
            participants: [
              LiveParticipant(
                id: 'anonymous-a',
                displayName: 'Client A',
                expiresAt: DateTime.utc(2026).add(const Duration(seconds: 30)),
              ),
            ],
          ),
        );
        async.elapse(const Duration(seconds: 20));
      });

      expect(opens, 1);
      expect(heartbeats, 2);
      expect(rosters.single.single.displayName, 'Client A');

      await presence.pause();
      fakeAsync((async) => async.elapse(const Duration(seconds: 20)));
      expect(heartbeats, 2);

      presence.resume();
      expect(opens, 2);
      await presence.dispose();
      fakeAsync((async) => async.elapse(const Duration(seconds: 20)));
      expect(heartbeats, 2);

      await changes.cancel();
      await frames.close();
    },
  );
}
