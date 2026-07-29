import 'package:serverpod_live_server/serverpod_live_server.dart';
import 'package:test/test.dart';

void main() {
  test('requires a positive retention bound', () {
    expect(
      () => LiveRetention(maxEventsPerChannel: 0),
      throwsA(isA<AssertionError>()),
    );
  });
}
