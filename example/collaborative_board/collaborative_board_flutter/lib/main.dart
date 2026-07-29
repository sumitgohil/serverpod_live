import 'dart:async';
import 'dart:convert';

import 'package:collaborative_board_client/collaborative_board_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart' as live;
import 'package:serverpod_live_flutter/serverpod_live_flutter.dart';

void main() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  runApp(CollaborativeBoardApp(serverUrl: await getServerUrl()));
}

class CollaborativeBoardApp extends StatelessWidget {
  const CollaborativeBoardApp({
    super.key,
    required this.serverUrl,
    this.startAutomatically = true,
  });
  final String serverUrl;
  final bool startAutomatically;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Collaborative board',
    theme: ThemeData(colorSchemeSeed: const Color(0xff5267dc)),
    home: _BoardScreen(
      serverUrl: serverUrl,
      startAutomatically: startAutomatically,
    ),
  );
}

class _BoardScreen extends StatefulWidget {
  const _BoardScreen({
    required this.serverUrl,
    required this.startAutomatically,
  });
  final String serverUrl;
  final bool startAutomatically;
  @override
  State<_BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<_BoardScreen> {
  _BoardView? _a;
  _BoardView? _b;
  Object? _error;
  late final LiveChannelLifecycle _lifecycle = LiveChannelLifecycle();

  @override
  void initState() {
    super.initState();
    if (widget.startAutomatically) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final a = _BoardView(
        Client(widget.serverUrl),
        'client-a',
        'Client A',
        _changed,
      );
      final b = _BoardView(
        Client(widget.serverUrl),
        'client-b',
        'Client B',
        _changed,
      );
      await Future.wait([a.start(), b.start()]);
      _lifecycle
        ..registerCollection(a.collection)
        ..registerCollection(b.collection)
        ..registerPresence(a.presence)
        ..registerPresence(b.presence);
      if (!mounted) return;
      setState(() {
        _a = a;
        _b = b;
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
    unawaited(_lifecycle.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = _a;
    final b = _b;
    return Scaffold(
      appBar: AppBar(title: const Text('Collaborative live collection')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _error != null
            ? Text(
                'Unable to load: $_error',
                key: const ValueKey('board-error'),
              )
            : a == null || b == null
            ? const Center(
                child: CircularProgressIndicator(
                  key: ValueKey('board-loading'),
                ),
              )
            : Column(
                children: [
                  const Text(
                    'Commands are server-authoritative; cards update only from durable collection events.',
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: _Panel(id: 'a', board: a),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _Panel(id: 'b', board: b),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      FilledButton(
                        key: const ValueKey('add-card-a'),
                        onPressed: a.commandPending
                            ? null
                            : () => a.addCard('Card ${a.cards.length + 1}'),
                        child: const Text('Add card from A'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('move-card-b'),
                        onPressed: b.commandPending || b.cards.isEmpty
                            ? null
                            : () => b.moveCard(b.cards.first),
                        child: const Text('Move first card from B'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('delete-card-a'),
                        onPressed: a.commandPending || a.cards.isEmpty
                            ? null
                            : () => a.deleteCard(a.cards.last),
                        child: const Text('Delete last card from A'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('pause-client-b'),
                        onPressed: b.pause,
                        child: const Text('Pause B'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('resume-client-b'),
                        onPressed: b.resume,
                        child: const Text('Resume B'),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.id, required this.board});
  final String id;
  final _BoardView board;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            board.displayName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            'Status: ${board.collection.status.name}',
            key: ValueKey('board-$id-status'),
          ),
          Text(
            'Cursor: ${board.collection.lastCursor}',
            key: ValueKey('board-$id-cursor'),
          ),
          Text(
            'Recovered: ${board.collection.recoveredEventCount}',
            key: ValueKey('board-$id-recovered'),
          ),
          Text(
            'Presence: ${board.presence.participants.length}',
            key: ValueKey('board-$id-presence-count'),
          ),
          Text(
            'Command: ${board.commandPending ? 'pending' : 'idle'}',
            key: ValueKey('board-$id-command-pending'),
          ),
          if (board.commandError != null)
            Text(
              board.commandError!,
              key: ValueKey('board-$id-command-error'),
            ),
          const Divider(),
          for (final participant in board.presence.participants)
            Text(
              participant.displayName,
              key: ValueKey('board-$id-presence-${participant.id}'),
            ),
          const Divider(),
          for (final card in board.cards)
            Text(
              '${card.title} · ${card.position}',
              key: ValueKey('board-$id-card-${card.id}'),
            ),
        ],
      ),
    ),
  );
}

class _BoardView {
  _BoardView(this.client, this.participantId, this.displayName, this._changed)
    : liveClient = live.LiveClient(live.Caller(client)),
      presence = live.LivePresence(
        live.Caller(client),
        join: live.LivePresenceJoin(
          channel: 'board:demo',
          participantId: participantId,
          displayName: displayName,
          metadataJson: '{"screen":"board"}',
        ),
      ),
      collection = live.LiveClient(live.Caller(client)).collection<BoardCard>(
        channel: 'board:demo:cards',
        codec: live.LiveCollectionCodec(
          eventType: 'board.cards',
          encode: _encodeMutation,
          decode: _decodeMutation,
        ),
        loadSnapshot: () async {
          final snapshot = await client.board.load();
          return live.LiveCollectionSnapshot(
            items: snapshot.cards,
            cursor: snapshot.cursor,
          );
        },
        itemId: (card) => card.id.toString(),
        compare: (left, right) {
          final byPosition = left.position.compareTo(right.position);
          return byPosition != 0
              ? byPosition
              : left.id.toString().compareTo(right.id.toString());
        },
      );

  final Client client;
  final String participantId;
  final String displayName;
  final VoidCallback _changed;
  final live.LiveClient liveClient;
  final live.LivePresence presence;
  final live.LiveCollection<BoardCard> collection;
  late final StreamSubscription<List<BoardCard>> _cards;
  late final StreamSubscription<List<live.LiveParticipant>> _presence;
  List<BoardCard> cards = [];
  bool commandPending = false;
  String? commandError;

  Future<void> start() async {
    _cards = collection.changes.listen((items) {
      cards = items;
      _changed();
    });
    _presence = presence.changes.listen((_) => _changed());
    presence.start();
    await collection.start();
    cards = collection.items;
  }

  Future<void> addCard(String title) => _command(_addCodec, {'title': title});
  Future<void> moveCard(BoardCard card) => _command(_moveCodec, {
    'id': card.id.toString(),
  });
  Future<void> deleteCard(BoardCard card) =>
      _command(_deleteCodec, {'id': card.id.toString()});
  Future<void> _command(
    live.LiveCommandCodec<Map<String, Object>> codec,
    Map<String, Object> value,
  ) async {
    commandPending = true;
    commandError = null;
    _changed();
    try {
      await liveClient.command(
        channel: 'board:demo',
        codec: codec,
        command: value,
        anonymousParticipantId: participantId,
      );
    } catch (error) {
      commandError = error.toString();
    } finally {
      commandPending = false;
      _changed();
    }
  }

  Future<void> pause() => collection.pause();
  void resume() => collection.resume();
  Future<void> dispose() async {
    await _cards.cancel();
    await _presence.cancel();
    await collection.dispose();
    await presence.dispose();
  }
}

const _addCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'board.addCard',
  encode: _encodeCommand,
);
const _moveCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'board.moveCard',
  encode: _encodeCommand,
);
const _deleteCodec = live.LiveCommandCodec<Map<String, Object>>(
  commandType: 'board.deleteCard',
  encode: _encodeCommand,
);
String _encodeCommand(Map<String, Object> value) => jsonEncode(value);
String _encodeMutation(live.LiveCollectionMutation<BoardCard> _) => '';
live.LiveCollectionMutation<BoardCard> _decodeMutation(String payload) {
  final json = jsonDecode(payload) as Map<String, dynamic>;
  if (json['kind'] == 'remove') {
    return live.LiveCollectionMutation.remove(itemId: json['itemId'] as String);
  }
  final item = json['item'] as Map<String, dynamic>;
  final card = BoardCard(
    id: live.UuidValue.fromString(item['id'] as String),
    board: item['board'] as String,
    title: item['title'] as String,
    position: item['position'] as int,
  );
  return live.LiveCollectionMutation.upsert(
    kind: json['kind'] == 'insert'
        ? live.LiveCollectionMutationKind.insert
        : live.LiveCollectionMutationKind.update,
    itemId: json['itemId'] as String,
    item: card,
  );
}
