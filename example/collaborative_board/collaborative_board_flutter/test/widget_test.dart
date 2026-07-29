import 'package:collaborative_board_flutter/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the durable channel proof interface', (tester) async {
    await tester.pumpWidget(
      const CollaborativeBoardApp(serverUrl: 'http://localhost:8080/'),
    );

    expect(find.text('Durable, resumable channels'), findsOneWidget);
    expect(find.byKey(const ValueKey('board-loading')), findsOneWidget);
  });
}
