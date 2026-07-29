import 'package:serverpod_live_server/src/services/live_event_store.dart';
import 'package:test/test.dart';

void main() {
  group('LiveResyncRequiredException', () {
    test('carries the channel name', () {
      const exception = LiveResyncRequiredException('demo:42');
      expect(exception.channel, 'demo:42');
    });
  });
}
