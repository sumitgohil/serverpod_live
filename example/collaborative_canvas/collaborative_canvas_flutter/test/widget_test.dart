import 'package:collaborative_canvas_flutter/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CollaborativeCanvasApp builds cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CollaborativeCanvasApp(enableLive: false));
    expect(find.text('Live Sync'), findsOneWidget);
  });
}
