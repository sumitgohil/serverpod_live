import 'package:serverpod_live_server/serverpod_live_server.dart';
import 'package:test/test.dart';

void main() {
  group('LiveRetention', () {
    test('requires a positive retention bound', () {
      expect(
        () => LiveRetention(maxEventsPerChannel: 0),
        throwsA(isA<AssertionError>()),
      );
    });

    test('rejects a negative retention bound', () {
      expect(
        () => LiveRetention(maxEventsPerChannel: -1),
        throwsA(isA<AssertionError>()),
      );
    });

    test('accepts a retention bound of one', () {
      const retention = LiveRetention(maxEventsPerChannel: 1);
      expect(retention.maxEventsPerChannel, 1);
    });

    test('accepts a large retention bound', () {
      const retention = LiveRetention(maxEventsPerChannel: 1000000);
      expect(retention.maxEventsPerChannel, 1000000);
    });
  });
}
