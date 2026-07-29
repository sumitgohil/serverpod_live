import 'dart:async';
import 'dart:convert';

import 'package:collaborative_board_client/collaborative_board_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart' as live;

void main() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  final serverUrl = await getServerUrl();
  runApp(CollaborativeBoardApp(serverUrl: serverUrl));
}

/// Demonstrates two independently recoverable subscriptions to one board.
class CollaborativeBoardApp extends StatelessWidget {
  const CollaborativeBoardApp({super.key, required this.serverUrl});

  final String serverUrl;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Durable Channels',
      theme: ThemeData(colorSchemeSeed: const Color(0xff5267dc)),
      home: CollaborativeBoardScreen(serverUrl: serverUrl),
    );
  }
}

class CollaborativeBoardScreen extends StatefulWidget {
  const CollaborativeBoardScreen({super.key, required this.serverUrl});

  final String serverUrl;

  @override
  State<CollaborativeBoardScreen> createState() =>
      _CollaborativeBoardScreenState();
}

class _CollaborativeBoardScreenState extends State<CollaborativeBoardScreen> {
  late final Client _clientA = Client(widget.serverUrl);
  late final Client _clientB = Client(widget.serverUrl);
  _BoardView? _boardA;
  _BoardView? _boardB;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final snapshots = await Future.wait([
        _clientA.board.load(),
        _clientB.board.load(),
      ]);
      final boardA = _BoardView(_clientA, snapshots[0], _changed);
      final boardB = _BoardView(_clientB, snapshots[1], _changed);
      boardA.start();
      boardB.start();
      if (!mounted) {
        await boardA.dispose();
        await boardB.dispose();
        return;
      }
      setState(() {
        _boardA = boardA;
        _boardB = boardB;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _moveCard() => _clientA.board.moveCard();

  @override
  void dispose() {
    unawaited(_boardA?.dispose());
    unawaited(_boardB?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final boardA = _boardA;
    final boardB = _boardB;
    return Scaffold(
      appBar: AppBar(title: const Text('Durable, resumable channels')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _error != null
            ? Text(
                'Unable to load the board: $_error',
                key: const ValueKey('board-error'),
              )
            : boardA == null || boardB == null
            ? const Center(
                child: CircularProgressIndicator(
                  key: ValueKey('board-loading'),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pause Client B, move Client A twice, then resume B to replay the two durable events.',
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: _BoardPanel(
                            id: 'a',
                            label: 'Client A',
                            board: boardA,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _BoardPanel(
                            id: 'b',
                            label: 'Client B',
                            board: boardB,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    children: [
                      FilledButton(
                        key: const ValueKey('move-card-a'),
                        onPressed: _moveCard,
                        child: const Text('Move card from Client A'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('pause-client-b'),
                        onPressed: boardB.pause,
                        child: const Text('Pause Client B'),
                      ),
                      OutlinedButton(
                        key: const ValueKey('resume-client-b'),
                        onPressed: boardB.resume,
                        child: const Text('Resume Client B'),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _BoardPanel extends StatelessWidget {
  const _BoardPanel({
    required this.id,
    required this.label,
    required this.board,
  });

  final String id;
  final String label;
  final _BoardView board;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            Text(
              'Card position: ${board.position}',
              key: ValueKey('board-$id-position'),
            ),
            Text(
              'Last cursor: ${board.channel.lastCursor}',
              key: ValueKey('board-$id-cursor'),
            ),
            Text(
              'Status: ${board.channel.status.name}',
              key: ValueKey('board-$id-status'),
            ),
            Text(
              'Recovered events: ${board.channel.recoveredEventCount}',
              key: ValueKey('board-$id-recovered-count'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardView {
  _BoardView(this.client, BoardSnapshot snapshot, this._changed)
    : position = snapshot.card.position,
      channel = live.LiveClient(live.Caller(client)).channel<CardMoved>(
        name: 'board:demo',
        codec: const live.LiveEventCodec(
          eventType: 'board.cardMoved',
          encode: _encodeMove,
          decode: _decodeMove,
        ),
      );

  final Client client;
  final VoidCallback _changed;
  final live.LiveChannel<CardMoved> channel;
  late final StreamSubscription<live.LiveChannelEvent<CardMoved>> _events;
  late final StreamSubscription<live.LiveChannelStatus> _statuses;
  int position;

  void start() {
    _events = channel.events.listen((event) {
      position = event.value.position;
      _changed();
    });
    _statuses = channel.statuses.listen((status) {
      if (status == live.LiveChannelStatus.resyncRequired) {
        unawaited(_refresh());
      }
      _changed();
    });
    channel.resume();
  }

  Future<void> pause() => channel.pause();

  void resume() => channel.resume();

  Future<void> _refresh() async {
    final snapshot = await client.board.refresh();
    position = snapshot.card.position;
    await channel.restartFrom(snapshot.cursor);
    _changed();
  }

  Future<void> dispose() async {
    await _events.cancel();
    await _statuses.cancel();
    await channel.dispose();
  }
}

String _encodeMove(CardMoved move) => jsonEncode({
  'cardId': move.cardId.toString(),
  'position': move.position,
});

CardMoved _decodeMove(String payload) {
  final json = jsonDecode(payload) as Map<String, dynamic>;
  return CardMoved(
    cardId: live.UuidValue.fromString(json['cardId'] as String),
    position: json['position'] as int,
  );
}
