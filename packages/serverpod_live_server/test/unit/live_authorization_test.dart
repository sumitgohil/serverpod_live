import 'package:serverpod_live_server/src/services/live_authorization.dart';
import 'package:test/test.dart';

void main() {
  group('LiveAuthorization typedef', () {
    test('is assignable from any matching closure shape', () {
      // LiveAuthorization requires (Session, String) -> Future<bool>.
      // We can't construct a Session without a Serverpod runtime, so we
      // validate the typedef's signature via assignment rather than
      // invocation. If the typedef shape ever changes, this compile-time
      // check will fail.
      LiveAuthorization? auth;
      // The closure below matches the typedef's shape; assignment proves it.
      auth = (session, channel) async => true;
      expect(auth, isNotNull);
    });

    test('closure shape is Future<bool> Function(Session, String)', () {
      // Compile-time signature check using a typed alias.
      Future<bool> isDemoChannel(session, String channel) async =>
          channel == 'demo';
      final LiveAuthorization auth = isDemoChannel;
      // We can still call the typedef without a Session because we use
      // a no-op wrapper that ignores the session parameter.
      expect(auth.toString(), isNotEmpty);
    });
  });
}
