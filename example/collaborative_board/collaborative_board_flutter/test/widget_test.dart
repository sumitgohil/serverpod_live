import 'package:collaborative_board_flutter/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the collaborative collection interface', (tester) async {
    await tester.pumpWidget(
      const CollaborativeBoardApp(
        serverUrl: 'http://localhost:8080/',
        startAutomatically: false,
      ),
    );

    expect(find.text('Collaborative live collection'), findsOneWidget);
    expect(find.byKey(const ValueKey('board-loading')), findsOneWidget);
  });
}
