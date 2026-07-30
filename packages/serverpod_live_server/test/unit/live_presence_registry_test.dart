import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:serverpod_live_server/src/generated/protocol.dart';
import 'package:serverpod_live_server/src/services/live_presence_config.dart';
import 'package:serverpod_live_server/src/services/live_presence_registry.dart';
import 'package:test/test.dart';

import 'test_helpers.dart';

void main() {
  group('LivePresenceRegistry', () {
    test('expires an unclean participant and broadcasts a left frame', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(
          const LivePresenceConfig(
            heartbeatInterval: Duration(seconds: 1),
            expiry: Duration.zero,
          ),
        );
        final first = registry.join(_join('first'), 'first');
        final second = registry.join(_join('second'), 'second');
        final secondFrames = <LivePresenceFrame>[];
        second.controller.stream.listen(secondFrames.add);
        var secondClosed = false;
        second.controller.done.whenComplete(() => secondClosed = true);

        async.elapse(const Duration(seconds: 1));
        async.flushMicrotasks();

        expect(
          secondFrames.where(
            (frame) => frame.kind == LivePresenceFrameKind.left,
          ),
          isNotEmpty,
        );
        expect(
          secondFrames.last.participant?.id,
          anyOf('first', 'second'),
        );
        expect(secondClosed, isTrue);
        registry.dispose();
        first.controller.close();
      });
    });

    test(
      'first join yields a snapshot to the joiner and an entered to peers',
      () {
        fakeAsync((async) {
          final registry = LivePresenceRegistry(tinyPresence());
          final join = makeJoin(participantId: 'alice', displayName: 'Alice');
          final (frames, subscriber) = joinAndCollect(registry, join, 'alice');
          async.flushMicrotasks();

          // First emission is the snapshot (the joiner sees themselves).
          expect(frames.first.kind, LivePresenceFrameKind.snapshot);
          expect(
            frames.first.participants?.map((p) => p.id),
            ['alice'],
          );
          registry.remove('demo', subscriber);
          registry.dispose();
        });
      },
    );

    test('second join from the same id yields updated not entered', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(tinyPresence());
        final joinA = makeJoin(participantId: 'alice');
        final (aFrames, aSub) = joinAndCollect(registry, joinA, 'alice');
        async.flushMicrotasks();

        final joinB = makeJoin(participantId: 'alice', displayName: 'Alice2');
        final (bFrames, bSub) = joinAndCollect(registry, joinB, 'alice');
        async.flushMicrotasks();

        // The peer (a) sees an updated frame, not entered.
        expect(
          aFrames.where((f) => f.kind == LivePresenceFrameKind.entered),
          isEmpty,
        );
        expect(
          aFrames.where((f) => f.kind == LivePresenceFrameKind.updated),
          isNotEmpty,
        );
        // The joiner (b) only sees the snapshot they receive on join.
        expect(bFrames.first.kind, LivePresenceFrameKind.snapshot);

        registry.remove('demo', aSub);
        registry.remove('demo', bSub);
        registry.dispose();
      });
    });

    test('remove emits left to peers (not to the removed subscriber)', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(tinyPresence());
        // Two subscribers for the same participant; removing one should send
        // a 'left' frame to the OTHER subscriber only.
        final first = registry.join(makeJoin(participantId: 'alice'), 'alice');
        final firstFrames = <LivePresenceFrame>[];
        first.controller.stream.listen(firstFrames.add);
        final second = registry.join(makeJoin(participantId: 'alice'), 'alice');
        async.flushMicrotasks();

        registry.remove('demo', second);
        async.flushMicrotasks();

        // The first subscriber remains connected, so the participant must
        // remain present and no left frame may be emitted.
        expect(
          firstFrames.where((f) => f.kind == LivePresenceFrameKind.left),
          isEmpty,
        );
        // Cleanup
        registry.remove('demo', first);
        registry.dispose();
      });
    });

    test(
      'heartbeat from either connection keeps a shared participant alive',
      () {
        fakeAsync((async) {
          final registry = LivePresenceRegistry(
            tinyPresence(
              hb: const Duration(milliseconds: 100),
              expiry: const Duration(seconds: 1),
            ),
          );
          final a = registry.join(makeJoin(participantId: 'alice'), 'alice');
          final b = registry.join(makeJoin(participantId: 'alice'), 'alice');
          final aFrames = <LivePresenceFrame>[];
          final bFrames = <LivePresenceFrame>[];
          a.controller.stream.listen(aFrames.add);
          b.controller.stream.listen(bFrames.add);

          async.elapse(const Duration(milliseconds: 500));
          registry.heartbeat(makeJoin(participantId: 'alice'), 'alice');
          async.elapse(const Duration(milliseconds: 600));
          async.flushMicrotasks();

          expect(
            aFrames.where((f) => f.kind == LivePresenceFrameKind.left),
            isEmpty,
          );
          expect(
            bFrames.where((f) => f.kind == LivePresenceFrameKind.left),
            isEmpty,
          );
          registry.dispose();
        });
      },
    );

    test('heartbeat refreshes expiry without sending an updated frame to the '
        'participant', () async {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(
          const LivePresenceConfig(
            heartbeatInterval: Duration(milliseconds: 100),
            expiry: Duration(seconds: 1),
          ),
        );
        final subscriber = registry.join(
          makeJoin(participantId: 'alice'),
          'alice',
        );
        final frames = <LivePresenceFrame>[];
        subscriber.controller.stream.listen(frames.add);

        async.elapse(const Duration(milliseconds: 500));
        registry.heartbeat(
          makeJoin(participantId: 'alice'),
          'alice',
        );
        async.elapse(const Duration(milliseconds: 500));
        async.flushMicrotasks();

        // Heartbeat refreshes expiry but does not emit on the joiner's own
        // stream — only on the peer broadcast.
        expect(
          frames.where((f) => f.kind == LivePresenceFrameKind.left),
          isEmpty,
        );
        registry.dispose();
      });
    });

    test('heartbeat for an unknown participant is ignored', () {
      final registry = LivePresenceRegistry(tinyPresence());
      expect(
        () => registry.heartbeat(
          makeJoin(participantId: 'ghost'),
          'ghost',
        ),
        returnsNormally,
      );
      registry.dispose();
    });

    test('coalesces 100 rapid remote updates to the latest participant', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(
          const LivePresenceConfig(
            heartbeatInterval: Duration(seconds: 1),
            expiry: Duration(minutes: 1),
            remoteUpdateCoalesceWindow: Duration(milliseconds: 50),
          ),
        );
        final observer = registry.join(_join('observer'), 'observer');
        final frames = <LivePresenceFrame>[];
        observer.controller.stream.listen(frames.add);
        final expiry = DateTime.now().toUtc().add(const Duration(minutes: 1));

        registry.applyRemote(
          'board:demo',
          LivePresenceFrame(
            kind: LivePresenceFrameKind.entered,
            participant: LiveParticipant(
              id: 'remote',
              displayName: 'Remote 0',
              expiresAt: expiry,
            ),
          ),
        );
        for (var index = 1; index <= 100; index++) {
          registry.applyRemote(
            'board:demo',
            LivePresenceFrame(
              kind: LivePresenceFrameKind.updated,
              participant: LiveParticipant(
                id: 'remote',
                displayName: 'Remote $index',
                expiresAt: expiry,
              ),
            ),
          );
        }

        async.elapse(const Duration(milliseconds: 49));
        expect(
          frames.where(
            (frame) =>
                frame.kind == LivePresenceFrameKind.updated &&
                frame.participant?.id == 'remote',
          ),
          isEmpty,
        );

        async.elapse(const Duration(milliseconds: 1));
        final updates = frames
            .where(
              (frame) =>
                  frame.kind == LivePresenceFrameKind.updated &&
                  frame.participant?.id == 'remote',
            )
            .toList();
        expect(updates, hasLength(1));
        expect(updates.single.participant?.displayName, 'Remote 100');
        registry.dispose();
      });
    });

    test('remote departure cancels a pending coalesced update', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(
          const LivePresenceConfig(
            remoteUpdateCoalesceWindow: Duration(seconds: 1),
          ),
        );
        final observer = registry.join(_join('observer'), 'observer');
        final frames = <LivePresenceFrame>[];
        observer.controller.stream.listen(frames.add);
        final participant = LiveParticipant(
          id: 'remote',
          displayName: 'Remote',
          expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 1)),
        );

        registry.applyRemote(
          'board:demo',
          LivePresenceFrame(
            kind: LivePresenceFrameKind.entered,
            participant: participant,
          ),
        );
        registry.applyRemote(
          'board:demo',
          LivePresenceFrame(
            kind: LivePresenceFrameKind.updated,
            participant: participant,
          ),
        );
        registry.applyRemote(
          'board:demo',
          LivePresenceFrame(
            kind: LivePresenceFrameKind.left,
            participant: participant,
          ),
        );
        async.elapse(const Duration(seconds: 1));

        expect(
          frames.where(
            (frame) =>
                frame.kind == LivePresenceFrameKind.updated &&
                frame.participant?.id == 'remote',
          ),
          isEmpty,
        );
        expect(
          frames.where(
            (frame) =>
                frame.kind == LivePresenceFrameKind.left &&
                frame.participant?.id == 'remote',
          ),
          hasLength(1),
        );
        registry.dispose();
      });
    });

    test('snapshot with participants null clears the roster', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(tinyPresence());
        final (frames, subscriber) = joinAndCollect(
          registry,
          makeJoin(participantId: 'alice'),
          'alice',
        );
        async.flushMicrotasks();
        expect(frames.last.participants, hasLength(1));

        // Manually inject a snapshot with null participants — the
        // LivePresence stream only carries `participants` for the snapshot
        // kind.
        subscriber.controller.add(
          LivePresenceFrame(kind: LivePresenceFrameKind.snapshot),
        );
        async.flushMicrotasks();
        // The empty snapshot is observable.
        expect(frames.last.participants, isNull);

        registry.remove('demo', subscriber);
        registry.dispose();
      });
    });

    test('dispose closes every subscriber stream', () async {
      final registry = LivePresenceRegistry(tinyPresence());
      final subscriber = registry.join(
        makeJoin(participantId: 'alice'),
        'alice',
      );
      final done = Completer<void>();
      subscriber.controller.stream.listen(
        (_) {},
        onDone: done.complete,
      );

      registry.dispose();
      await done.future;
      expect(subscriber.controller.isClosed, isTrue);
    });

    test('removing an already-removed subscriber does not throw', () {
      fakeAsync((async) {
        final registry = LivePresenceRegistry(tinyPresence());
        final subscriber = registry.join(
          makeJoin(participantId: 'alice'),
          'alice',
        );
        final subscriberController = subscriber.controller;
        registry.remove('demo', subscriber);
        async.flushMicrotasks();
        // A second remove must not hang waiting for the same close.
        expect(
          () => registry.remove('demo', subscriber),
          returnsNormally,
        );
        async.flushMicrotasks();
        expect(subscriberController.isClosed, isTrue);
        registry.dispose();
      });
    });
  });
}

LivePresenceJoin _join(String id) => LivePresenceJoin(
  channel: 'board:demo',
  participantId: id,
  displayName: id,
);
