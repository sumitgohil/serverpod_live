import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_team_todos_flutter/main.dart';

void main() {
  testWidgets('shows the shared-team-todos shell without connecting', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TeamTodosApp(
        serverUrl: 'http://localhost:8080',
        startAutomatically: false,
      ),
    );

    expect(find.text('Shared team todos'), findsOneWidget);
    expect(find.byKey(const ValueKey('todo-loading')), findsOneWidget);
  });
}
