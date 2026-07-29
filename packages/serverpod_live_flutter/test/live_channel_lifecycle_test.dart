import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:serverpod_live_flutter/serverpod_live_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pauses in the background and resumes in the foreground', (
    tester,
  ) async {
    final channel =
        LiveClient.withOpener(
          (_) => Stream<LiveFrame>.multi((_) {}),
        ).channel<String>(
          name: 'board:demo',
          codec: const LiveEventCodec(
            eventType: 'cardMoved',
            encode: _encode,
            decode: _decode,
          ),
        );
    final lifecycle = LiveChannelLifecycle()..register(channel);

    channel.resume();
    expect(channel.status, LiveChannelStatus.connected);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(channel.status, LiveChannelStatus.paused);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(channel.status, LiveChannelStatus.connected);

    await lifecycle.dispose();
  });
}

String _encode(String value) => value;

String _decode(String value) => value;
