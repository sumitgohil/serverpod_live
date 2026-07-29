import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart' as live;
import 'package:serverpod_live_flutter/serverpod_live_flutter.dart';
import 'package:shared_team_todos_client/shared_team_todos_client.dart';

/// Kept for the generated authentication screens included with the scaffold.
late final Client client;

void main() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  final serverUrl = await getServerUrl();
  client = Client(serverUrl);
  runApp(TeamTodosApp(serverUrl: serverUrl));
}

/// A two-member task board that demonstrates durable collaboration locally.
class TeamTodosApp extends StatelessWidget {
  const TeamTodosApp({
    super.key,
    required this.serverUrl,
    this.startAutomatically = true,
  });

  final String serverUrl;
  final bool startAutomatically;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shared team todos',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff2563eb),
      brightness: Brightness.light,
    ),
    home: _TeamTodosScreen(
      serverUrl: serverUrl,
      startAutomatically: startAutomatically,
    ),
  );
}

class _TeamTodosScreen extends StatefulWidget {
  const _TeamTodosScreen({
    required this.serverUrl,
    required this.startAutomatically,
  });

  final String serverUrl;
  final bool startAutomatically;

  @override
  State<_TeamTodosScreen> createState() => _TeamTodosScreenState();
}

class _TeamTodosScreenState extends State<_TeamTodosScreen> {
  _TeamView? _maya;
  _TeamView? _noah;
  Object? _error;
  late final LiveChannelLifecycle _lifecycle = LiveChannelLifecycle();

  @override
  void initState() {
    super.initState();
    if (widget.startAutomatically) unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final maya = _TeamView(
        client: Client(widget.serverUrl),
        participantId: 'maya-demo',
        displayName: 'Maya',
        onChanged: _changed,
      );
      final noah = _TeamView(
        client: Client(widget.serverUrl),
        participantId: 'noah-demo',
        displayName: 'Noah',
        onChanged: _changed,
      );
      await Future.wait([maya.start(), noah.start()]);
      _lifecycle
        ..registerCollection(maya.todos)
        ..registerCollection(noah.todos)
        ..registerPresence(maya.presence)
        ..registerPresence(noah.presence);
      if (!mounted) return;
      setState(() {
        _maya = maya;
        _noah = noah;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    unawaited(_dispose());
    super.dispose();
  }

  Future<void> _dispose() async {
    await _maya?.cancelListeners();
    await _noah?.cancelListeners();
    await _lifecycle.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maya = _maya;
    final noah = _noah;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared team todos'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: Text('Durable local collaboration')),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _error != null
            ? Text('Unable to load: $_error', key: const ValueKey('todo-error'))
            : maya == null || noah == null
            ? const Center(
                child: CircularProgressIndicator(
                  key: ValueKey('todo-loading'),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Tasks change only after a server-authoritative command becomes a durable collection event.',
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: _MemberPanel(id: 'maya', member: maya),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _MemberPanel(id: 'noah', member: noah),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        key: const ValueKey('add-todo-maya'),
                        onPressed: maya.commandPending
                            ? null
                            : () => maya.addTodo(
                                title:
                                    'Plan release ${maya.todos.items.length + 1}',
                                assignee: 'Maya',
                                priority: 3,
                              ),
                        icon: const Icon(Icons.add_task),
                        label: const Text('Add task from Maya'),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('toggle-first-noah'),
                        onPressed: noah.commandPending || noah.items.isEmpty
                            ? null
                            : () => noah.toggle(noah.items.first),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Complete first from Noah'),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('assign-first-noah'),
                        onPressed: noah.commandPending || noah.items.isEmpty
                            ? null
                            : () => noah.assign(noah.items.first, 'Noah'),
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Assign first to Noah'),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('delete-completed-maya'),
                        onPressed:
                            maya.commandPending ||
                                !maya.items.any((todo) => todo.completed)
                            ? null
                            : () => maya.delete(
                                maya.items.firstWhere((todo) => todo.completed),
                              ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete completed from Maya'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('pause-noah'),
                        onPressed: noah.pause,
                        child: const Text('Pause Noah'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('resume-noah'),
                        onPressed: noah.resume,
                        child: const Text('Resume Noah'),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _MemberPanel extends StatelessWidget {
  const _MemberPanel({required this.id, required this.member});

  final String id;
  final _TeamView member;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            member.displayName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            'Status: ${member.todos.status.name}',
            key: ValueKey('todo-$id-status'),
          ),
          Text(
            'Cursor: ${member.todos.lastCursor}',
            key: ValueKey('todo-$id-cursor'),
          ),
          Text(
            'Recovered: ${member.todos.recoveredEventCount}',
            key: ValueKey('todo-$id-recovered'),
          ),
          Text(
            'Presence: ${member.presence.participants.length}',
            key: ValueKey('todo-$id-presence-count'),
          ),
          Text(
            'Command: ${member.commandPending ? 'pending' : 'idle'}',
            key: ValueKey('todo-$id-command-state'),
          ),
          if (member.commandError case final error?)
            Text(error, key: ValueKey('todo-$id-command-error')),
          const Divider(),
          Wrap(
            spacing: 6,
            children: [
              for (final participant in member.presence.participants)
                Chip(
                  label: Text(participant.displayName),
                  key: ValueKey('todo-$id-presence-${participant.id}'),
                ),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView.separated(
              itemCount: member.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final todo = member.items[index];
                return ListTile(
                  key: ValueKey('todo-$id-task-${todo.id}'),
                  leading: Icon(
                    todo.completed
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: todo.completed ? Colors.green : null,
                  ),
                  title: Text(todo.title),
                  subtitle: Text(
                    'Assigned to ${todo.assignee} · P${todo.priority}',
                  ),
                  trailing: Text(todo.completed ? 'Done' : 'Open'),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _TeamView {
  _TeamView({
    required this.client,
    required this.participantId,
    required this.displayName,
    required VoidCallback onChanged,
  }) : _onChanged = onChanged,
       liveClient = live.LiveClient(live.Caller(client)),
       presence = live.LivePresence(
         live.Caller(client),
         join: live.LivePresenceJoin(
           channel: _teamChannel,
           participantId: participantId,
           displayName: displayName,
           metadataJson: jsonEncode({'role': 'team member'}),
         ),
       ),
       todos = live.LiveClient(live.Caller(client)).collection<TeamTodo>(
         channel: _todosChannel,
         codec: live.LiveCollectionCodec(
           eventType: _todosEventType,
           encode: _encodeMutation,
           decode: _decodeMutation,
         ),
         loadSnapshot: () async {
           final snapshot = await client.teamTodos.load();
           return live.LiveCollectionSnapshot(
             items: snapshot.todos,
             cursor: snapshot.cursor,
           );
         },
         itemId: (todo) => todo.id.toString(),
         compare: (left, right) => left.position != right.position
             ? left.position.compareTo(right.position)
             : left.id.toString().compareTo(right.id.toString()),
       );

  final Client client;
  final String participantId;
  final String displayName;
  final VoidCallback _onChanged;
  final live.LiveClient liveClient;
  final live.LivePresence presence;
  final live.LiveCollection<TeamTodo> todos;
  late final StreamSubscription<List<TeamTodo>> _tasksSubscription;
  late final StreamSubscription<List<live.LiveParticipant>>
  _presenceSubscription;
  List<TeamTodo> items = [];
  bool commandPending = false;
  String? commandError;

  Future<void> start() async {
    _tasksSubscription = todos.changes.listen((next) {
      items = next;
      _onChanged();
    });
    _presenceSubscription = presence.changes.listen((_) => _onChanged());
    presence.start();
    await todos.start();
    items = todos.items;
  }

  Future<void> addTodo({
    required String title,
    required String assignee,
    required int priority,
  }) => _command(_addTodoCodec, {
    'title': title,
    'assignee': assignee,
    'priority': priority,
  });

  Future<void> toggle(TeamTodo todo) => _command(_toggleTodoCodec, {
    'id': todo.id.toString(),
    'completed': !todo.completed,
  });

  Future<void> assign(TeamTodo todo, String assignee) => _command(
    _assignTodoCodec,
    {'id': todo.id.toString(), 'assignee': assignee},
  );

  Future<void> delete(TeamTodo todo) =>
      _command(_deleteTodoCodec, {'id': todo.id.toString()});

  Future<void> _command(
    live.LiveCommandCodec<Map<String, Object>> codec,
    Map<String, Object> command,
  ) async {
    commandPending = true;
    commandError = null;
    _onChanged();
    try {
      await liveClient.command(
        channel: _teamChannel,
        codec: codec,
        command: command,
        anonymousParticipantId: participantId,
      );
    } catch (error) {
      commandError = error.toString();
    } finally {
      commandPending = false;
      _onChanged();
    }
  }

  Future<void> pause() => todos.pause();
  void resume() => todos.resume();
  Future<void> cancelListeners() => Future.wait([
    _tasksSubscription.cancel(),
    _presenceSubscription.cancel(),
  ]);
}

const _teamChannel = 'team:demo';
const _todosChannel = 'team:demo:todos';
const _todosEventType = 'team.todos';
const _addTodoCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'team.addTodo',
  encode: _encodeCommand,
);
const _toggleTodoCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'team.toggleTodo',
  encode: _encodeCommand,
);
const _assignTodoCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'team.assignTodo',
  encode: _encodeCommand,
);
const _deleteTodoCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'team.deleteTodo',
  encode: _encodeCommand,
);

String _encodeCommand(Map<String, Object> value) => jsonEncode(value);
String _encodeMutation(live.LiveCollectionMutation<TeamTodo> _) => '';

live.LiveCollectionMutation<TeamTodo> _decodeMutation(String payload) {
  final json = jsonDecode(payload) as Map<String, dynamic>;
  if (json['kind'] == 'remove') {
    return live.LiveCollectionMutation.remove(itemId: json['itemId'] as String);
  }
  final item = json['item'] as Map<String, dynamic>;
  final todo = TeamTodo(
    id: live.UuidValue.fromString(item['id'] as String),
    team: item['team'] as String,
    title: item['title'] as String,
    assignee: item['assignee'] as String,
    priority: item['priority'] as int,
    completed: item['completed'] as bool,
    position: item['position'] as int,
  );
  return live.LiveCollectionMutation.upsert(
    kind: json['kind'] == 'insert'
        ? live.LiveCollectionMutationKind.insert
        : live.LiveCollectionMutationKind.update,
    itemId: json['itemId'] as String,
    item: todo,
  );
}
