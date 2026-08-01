import 'dart:convert';

import 'package:serverpod_live_client/serverpod_live_client.dart';

class TodoChanged {
  const TodoChanged({required this.id, required this.completed});

  final String id;
  final bool completed;
}

final todoChangedCodec = LiveEventCodec<TodoChanged>(
  eventType: 'todo.changed',
  encode: (event) => jsonEncode({
    'id': event.id,
    'completed': event.completed,
  }),
  decode: (payloadJson) {
    final json = jsonDecode(payloadJson) as Map<String, dynamic>;
    return TodoChanged(
      id: json['id']! as String,
      completed: json['completed']! as bool,
    );
  },
);

LiveChannel<TodoChanged> openTodoChannel(Caller moduleCaller) {
  final channel = LiveClient(moduleCaller).channel<TodoChanged>(
    name: 'team:acme:todos',
    codec: todoChangedCodec,
  );
  channel.events.listen((event) {
    print('Todo ${event.value.id} is ${event.value.completed}.');
  });
  channel.resume();
  return channel;
}

void main() {
  print('Pass your generated module caller to openTodoChannel.');
}
