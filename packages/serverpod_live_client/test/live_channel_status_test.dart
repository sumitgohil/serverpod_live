import 'package:serverpod_live_client/serverpod_live_client.dart';
import 'package:test/test.dart';

void main() {
  group('LiveChannelStatus', () {
    test('contains exactly seven declared values', () {
      expect(LiveChannelStatus.values, hasLength(7));
      expect(
        LiveChannelStatus.values.toSet(),
        {
          LiveChannelStatus.connecting,
          LiveChannelStatus.connected,
          LiveChannelStatus.recovering,
          LiveChannelStatus.synchronized,
          LiveChannelStatus.resyncRequired,
          LiveChannelStatus.paused,
          LiveChannelStatus.failed,
        },
      );
    });
  });
}
