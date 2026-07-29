import 'package:fake_async/fake_async.dart';
import 'package:serverpod_live_server/src/generated/protocol.dart';
import 'package:serverpod_live_server/src/services/live_presence_config.dart';
import 'package:serverpod_live_server/src/services/live_presence_registry.dart';
import 'package:test/test.dart';

void main() {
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
        secondFrames.where((frame) => frame.kind == LivePresenceFrameKind.left),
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
}

LivePresenceJoin _join(String id) => LivePresenceJoin(
  channel: 'board:demo',
  participantId: id,
  displayName: id,
);
