import 'package:serverpod_live_server/serverpod_live_server.dart';
import 'package:test/test.dart';

import 'package:shared_team_todos_server/src/todos/team_todos_service.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  setUpAll(() {
    final live = LiveServer.createForTesting(
      authorize: (session, channel) async =>
          channel == TeamTodosService.teamChannel ||
          channel == TeamTodosService.todosChannel,
    );
    TeamTodosService().registerCommands(live);
  });

  withServerpod('Given the shared team-todos endpoint', (
    sessionBuilder,
    endpoints,
  ) {
    test(
      'when loading an empty team then returns a cursor-bound snapshot',
      () async {
        final snapshot = await endpoints.teamTodos.load(sessionBuilder);

        expect(snapshot.todos, isEmpty);
        expect(snapshot.cursor, greaterThanOrEqualTo(0));
      },
    );
  });
}
