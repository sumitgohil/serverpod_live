@Tags(['stress'])
library;

import 'package:fake_async/fake_async.dart';
import 'package:serverpod_live_server/src/generated/protocol.dart';
import 'package:serverpod_live_server/src/services/live_presence_config.dart';
import 'package:serverpod_live_server/src/services/live_presence_registry.dart';
import 'package:test/test.dart';

void main() {
  test('coalesces 100,000 updates across 10,000 participants', () {
    fakeAsync((async) {
      const participantCount = 10000;
      const updatesPerParticipant = 10;
      final registry = LivePresenceRegistry(
        const LivePresenceConfig(
          heartbeatInterval: Duration(minutes: 1),
          expiry: Duration(hours: 1),
          remoteUpdateCoalesceWindow: Duration(milliseconds: 10),
        ),
      );
      final observer = registry.join(
        LivePresenceJoin(
          channel: 'stress:presence',
          participantId: 'observer',
          displayName: 'Observer',
        ),
        'observer',
      );
      var updateCount = 0;
      var finalStateCount = 0;
      observer.controller.stream.listen((frame) {
        if (frame.kind != LivePresenceFrameKind.updated) return;
        final participant = frame.participant;
        if (participant == null || participant.id == 'observer') return;
        updateCount++;
        if (participant.displayName.endsWith('revision 10')) {
          finalStateCount++;
        }
      });
      final expiresAt = DateTime.utc(2030);

      for (var participant = 0; participant < participantCount; participant++) {
        registry.applyRemote(
          'stress:presence',
          LivePresenceFrame(
            kind: LivePresenceFrameKind.entered,
            participant: LiveParticipant(
              id: 'participant:$participant',
              displayName: 'Participant $participant revision 0',
              expiresAt: expiresAt,
            ),
          ),
        );
      }
      for (var revision = 1; revision <= updatesPerParticipant; revision++) {
        for (
          var participant = 0;
          participant < participantCount;
          participant++
        ) {
          registry.applyRemote(
            'stress:presence',
            LivePresenceFrame(
              kind: LivePresenceFrameKind.updated,
              participant: LiveParticipant(
                id: 'participant:$participant',
                displayName: 'Participant $participant revision $revision',
                expiresAt: expiresAt,
              ),
            ),
          );
        }
      }

      async.elapse(const Duration(milliseconds: 10));

      expect(updateCount, participantCount);
      expect(finalStateCount, participantCount);

      registry.applyRemote(
        'stress:presence',
        LivePresenceFrame(
          kind: LivePresenceFrameKind.updated,
          participant: LiveParticipant(
            id: 'participant:0',
            displayName: 'Participant 0 revision 11',
            expiresAt: expiresAt,
          ),
        ),
      );
      async.elapse(const Duration(milliseconds: 10));
      expect(updateCount, participantCount + 1);
      registry.dispose();
    });
  });
}
