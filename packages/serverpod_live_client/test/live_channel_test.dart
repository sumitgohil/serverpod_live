import 'dart:async';

import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  const codec = LiveEventCodec<int>(
    eventType: 'cardMoved',
    encode: _encode,
    decode: _decode,
  );

  test('codec round trips explicit JSON payloads', () {
    expect(codec.decode(codec.encode(42)), 42);
  });

  test('applies contiguous cursors once and drops duplicates', () async {
    final frames = StreamController<LiveFrame>.broadcast();
    final channel = LiveClient.withOpener((_) => frames.stream).channel<int>(
      name: 'board:demo',
      codec: codec,
    );
    final applied = <int>[];
    final listener = channel.events.listen(
      (event) => applied.add(event.cursor),
    );

    channel.resume();
    frames
      ..add(_eventFrame(1))
      ..add(_eventFrame(1))
      ..add(_eventFrame(2));
    await Future<void>.delayed(Duration.zero);

    expect(applied, [1, 2]);
    expect(channel.lastCursor, 2);

    await listener.cancel();
    await channel.dispose();
    await frames.close();
  });

  test('reopens from the last contiguous cursor after a gap', () async {
    final frames = StreamController<LiveFrame>.broadcast();
    final requests = <LiveSubscription>[];
    final statuses = <LiveChannelStatus>[];
    final channel =
        LiveClient.withOpener((subscription) {
          requests.add(subscription);
          return frames.stream;
        }).channel<int>(
          name: 'board:demo',
          codec: codec,
          retryDelay: (_) => Duration.zero,
        );
    final statusListener = channel.statuses.listen(statuses.add);

    channel.resume();
    frames.add(_eventFrame(2));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(statuses, contains(LiveChannelStatus.recovering));
    expect(requests.last.afterCursor, 0);

    await statusListener.cancel();
    await channel.dispose();
    await frames.close();
  });
}

String _encode(int value) => '{"position":$value}';

int _decode(String payloadJson) =>
    int.parse(payloadJson.replaceAll(RegExp(r'[^0-9]'), ''));

LiveFrame _eventFrame(int cursor) {
  return LiveFrame(
    kind: LiveFrameKind.event,
    event: LiveEvent(
      eventId: UuidValue.fromString(
        '00000000-0000-7000-8000-00000000000$cursor',
      ),
      channel: 'board:demo',
      cursor: cursor,
      eventType: 'cardMoved',
      payloadJson: _encode(cursor),
      createdAt: DateTime.utc(2026),
    ),
  );
}
