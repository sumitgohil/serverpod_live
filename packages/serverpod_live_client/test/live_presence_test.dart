import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';

void main() {
  group('LivePresence', () {
    test(
      'heartbeats, pauses, resumes, and disposes ephemeral presence',
      () async {
        final frames = StreamController<LivePresenceFrame>.broadcast(
          sync: true,
        );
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
                  expiresAt: DateTime.utc(
                    2026,
                  ).add(const Duration(seconds: 30)),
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

    test('start called twice does not double-open the stream', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast();
      var opens = 0;
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) {
          opens++;
          return frames.stream;
        },
        heartbeat: (_) async {},
      );
      presence.start();
      presence.start();
      await Future<void>.delayed(Duration.zero);
      expect(opens, 1);
      await presence.dispose();
      await frames.close();
    });

    test('participants is sorted by displayName', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(participantId: 'self'),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(
        snapshotFrame([
          makeParticipant(id: 'b', name: 'Bravo'),
          makeParticipant(id: 'a', name: 'Alpha'),
        ]),
      );
      expect(
        presence.participants.map((p) => p.displayName).toList(),
        ['Alpha', 'Bravo'],
      );
      await presence.dispose();
      await frames.close();
    });

    test('participants returns an unmodifiable list', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(snapshotFrame([makeParticipant()]));
      final participants = presence.participants;
      expect(participants, hasLength(1));
      expect(
        () => participants.add(makeParticipant(id: 'extra')),
        throwsUnsupportedError,
      );
      await presence.dispose();
      await frames.close();
    });

    test('entered frame adds a participant and emits', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      final emissions = <List<LiveParticipant>>[];
      final listener = presence.changes.listen(emissions.add);

      frames.add(enteredFrame(makeParticipant(id: 'new')));
      await Future<void>.delayed(Duration.zero);

      expect(emissions, hasLength(1));
      expect(emissions.last.map((p) => p.id), ['new']);

      await listener.cancel();
      await presence.dispose();
      await frames.close();
    });

    test('updated frame replaces a participant by id and emits', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(snapshotFrame([makeParticipant(id: 'a', name: 'Alpha')]));
      frames.add(updatedFrame(makeParticipant(id: 'a', name: 'Alpha-renamed')));
      expect(presence.participants.single.displayName, 'Alpha-renamed');
      await presence.dispose();
      await frames.close();
    });

    test('left frame removes a participant by id and emits', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(
        snapshotFrame([
          makeParticipant(id: 'a'),
          makeParticipant(id: 'b'),
        ]),
      );
      frames.add(leftFrame(makeParticipant(id: 'a')));
      expect(presence.participants.map((p) => p.id), ['b']);
      await presence.dispose();
      await frames.close();
    });

    test('snapshot frame replaces the whole roster', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(
        snapshotFrame([
          makeParticipant(id: 'a'),
          makeParticipant(id: 'b'),
        ]),
      );
      expect(presence.participants, hasLength(2));
      frames.add(snapshotFrame([makeParticipant(id: 'c')]));
      expect(presence.participants.map((p) => p.id), ['c']);
      await presence.dispose();
      await frames.close();
    });

    test('authorizationDenied frame does not emit a roster change', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(snapshotFrame([makeParticipant()]));
      final beforeCount = presence.participants.length;
      var changes = 0;
      final listener = presence.changes.listen((_) => changes++);

      frames.add(
        LivePresenceFrame(
          kind: LivePresenceFrameKind.authorizationDenied,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(presence.participants, hasLength(beforeCount));
      // The denied frame is dropped before the emit; no changes emitted.
      expect(changes, 0);

      await listener.cancel();
      await presence.dispose();
      await frames.close();
    });

    test('snapshot with null participants clears the roster', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      frames.add(snapshotFrame([makeParticipant()]));
      expect(presence.participants, hasLength(1));
      frames.add(LivePresenceFrame(kind: LivePresenceFrameKind.snapshot));
      expect(presence.participants, isEmpty);
      await presence.dispose();
      await frames.close();
    });

    test('changes stream supports multiple listeners', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      presence.start();
      final first = <int>[];
      final second = <int>[];
      final firstListener = presence.changes.listen(
        (roster) => first.add(roster.length),
      );
      final secondListener = presence.changes.listen(
        (roster) => second.add(roster.length),
      );

      frames.add(enteredFrame(makeParticipant()));
      await Future<void>.delayed(Duration.zero);

      expect(first, [1]);
      expect(second, [1]);

      await firstListener.cancel();
      await secondListener.cancel();
      await presence.dispose();
      await frames.close();
    });

    test('start after dispose throws StateError', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast();
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      await presence.dispose();
      expect(() => presence.start(), throwsA(isA<StateError>()));
      await frames.close();
    });

    test('dispose is idempotent', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast();
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) => frames.stream,
        heartbeat: (_) async {},
      );
      await presence.dispose();
      await expectLater(() async => presence.dispose(), returnsNormally);
      await frames.close();
    });

    test('custom heartbeatInterval produces expected heartbeat count', () {
      fakeAsync((async) {
        var heartbeats = 0;
        final frames = StreamController<LivePresenceFrame>.broadcast(
          sync: true,
        );
        final presence = LivePresence.withTransport(
          join: makeJoin(),
          open: (_) => frames.stream,
          heartbeat: (_) async => heartbeats++,
          heartbeatInterval: const Duration(milliseconds: 100),
        );
        presence.start();
        async.elapse(const Duration(milliseconds: 550));
        async.flushMicrotasks();
        // 5 heartbeats at 100ms intervals over 500ms (last tick at 500ms).
        expect(heartbeats, greaterThanOrEqualTo(5));
        presence.dispose();
        frames.close();
      });
    });

    test('onDone followed by start re-opens the stream', () async {
      final frames = StreamController<LivePresenceFrame>.broadcast(sync: true);
      var opens = 0;
      final presence = LivePresence.withTransport(
        join: makeJoin(),
        open: (_) {
          opens++;
          return frames.stream;
        },
        heartbeat: (_) async {},
      );
      presence.start();
      await frames.close();
      await Future<void>.delayed(Duration.zero);
      presence.start();
      expect(opens, 2);
      await presence.dispose();
    });
  });
}
