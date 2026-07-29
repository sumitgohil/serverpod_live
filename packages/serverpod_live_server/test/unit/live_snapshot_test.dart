import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;
import 'package:test/test.dart';

void main() {
  group('LiveSnapshot', () {
    test('pairs a value with the cursor it was read at', () {
      const snapshot = LiveSnapshot<String>(value: 'hello', cursor: 7);
      expect(snapshot.value, 'hello');
      expect(snapshot.cursor, 7);
    });

    test('supports nullable values', () {
      const snapshot = LiveSnapshot<String?>(value: null, cursor: 0);
      expect(snapshot.value, isNull);
      expect(snapshot.cursor, 0);
    });

    test('supports collection values', () {
      const snapshot = LiveSnapshot<List<int>>(value: [1, 2, 3], cursor: 2);
      expect(snapshot.value, [1, 2, 3]);
      expect(snapshot.cursor, 2);
    });
  });
}
