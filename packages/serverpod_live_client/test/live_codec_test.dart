import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  group('LiveEventCodec', () {
    test('round-trips a value via encode and decode', () {
      final codec = LiveEventCodec<int>(
        eventType: 'cardMoved',
        encode: (v) => '$v',
        decode: (v) => int.parse(v),
      );
      expect(codec.decode(codec.encode(42)), 42);
      expect(codec.eventType, 'cardMoved');
    });

    test('field identity is preserved across const construction', () {
      String encode(int v) => '$v';
      int decode(String v) => int.parse(v);
      final codecA = LiveEventCodec<int>(
        eventType: 'demo',
        encode: encode,
        decode: decode,
      );
      final codecB = LiveEventCodec<int>(
        eventType: 'demo',
        encode: encode,
        decode: decode,
      );
      expect(identical(codecA.encode, codecB.encode), isTrue);
      expect(identical(codecA.decode, codecB.decode), isTrue);
    });
  });

  group('LiveCommandCodec', () {
    test('carries commandType through', () {
      final codec = LiveCommandCodec<String>(
        commandType: 'board.addCard',
        encode: (v) => '{"title":"$v"}',
      );
      expect(codec.commandType, 'board.addCard');
      expect(codec.encode('First card'), '{"title":"First card"}');
    });
  });
}
