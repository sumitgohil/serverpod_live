import 'dart:async';
import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;
import 'package:serverpod_live_server/src/endpoints/live_endpoint.dart';
import 'package:test/test.dart';

import 'package:collaborative_board_server/src/board/board_service.dart';
import 'package:collaborative_board_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late LiveServer live;
  late Completer<void> publishedInsideTransaction;
  late Completer<void> allowTransactionCommit;

  setUpAll(() {
    live = LiveServer.createForTesting(
      authorize: (session, channel) async =>
          channel == BoardService.demoChannel ||
          channel == BoardService.cardsChannel,
    );
    BoardService().registerCommands(live);
    live.commands.register(
      commandType: 'board.deferFanout',
      authorize: (session, request) async => true,
      handle: (session, request, transaction) async {
        final event = await live.publish(
          session,
          channel: BoardService.cardsChannel,
          eventType: BoardService.cardsEventType,
          payloadJson: '{}',
          transaction: transaction,
          mutate: (_) async {},
        );
        publishedInsideTransaction.complete();
        await allowTransactionCommit.future;
        return LiveCommandResult.accepted(
          eventCursor: event.cursor,
          events: [event],
        );
      },
    );
  });

  withServerpod('Given collaborative board commands', (sessionBuilder, _) {
    test(
      'replays an idempotent receipt without duplicating data or events',
      () async {
        final request = _request(
          commandType: 'board.addCard',
          payload: {'title': 'Idempotent card'},
        );

        final first = await _execute(sessionBuilder, request);
        final second = await _execute(sessionBuilder, request);

        expect(first.accepted, isTrue);
        expect(second.commandId, first.commandId);
        expect(second.eventCursor, first.eventCursor);
        expect(await _cardCount(sessionBuilder), 1);
        expect(await _eventCount(sessionBuilder), 1);
        expect(await _receiptCount(sessionBuilder), 1);
      },
    );

    test(
      'rejects malformed payloads and unauthorized command channels',
      () async {
        final malformed = await _execute(
          sessionBuilder,
          _request(commandType: 'board.addCard', payloadJson: '{'),
        );
        final denied = await _execute(
          sessionBuilder,
          _request(
            commandType: 'board.addCard',
            channel: 'board:private',
            payload: {'title': 'Denied'},
          ),
        );

        expect(malformed.accepted, isFalse);
        expect(malformed.message, contains('title'));
        expect(denied.accepted, isFalse);
        expect(denied.message, 'Command access denied.');
        expect(await _cardCount(sessionBuilder), 0);
        expect(await _eventCount(sessionBuilder), 0);
      },
    );

    test(
      'keeps the application mutation and durable event atomic on rollback',
      () async {
        live.commands.register(
          commandType: 'board.failAfterMutation',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async {
            await live.publish(
              session,
              channel: BoardService.cardsChannel,
              eventType: BoardService.cardsEventType,
              payloadJson: '{}',
              transaction: transaction,
              mutate: (publishTransaction) => BoardCard.db.insertRow(
                session,
                BoardCard(
                  id: UuidValue.fromString(Uuid().v7()),
                  board: BoardService.demoChannel,
                  title: 'Rolled back',
                  position: 0,
                ),
                transaction: publishTransaction,
              ),
            );
            throw StateError('Force transaction rollback.');
          },
        );

        await expectLater(
          _execute(
            sessionBuilder,
            _request(commandType: 'board.failAfterMutation'),
          ),
          throwsA(isA<StateError>()),
        );

        expect(await _cardCount(sessionBuilder), 0);
        expect(await _eventCount(sessionBuilder), 0);
        expect(await _receiptCount(sessionBuilder), 0);
      },
    );

    test('fans out a command event only after its receipt commits', () async {
      publishedInsideTransaction = Completer<void>();
      allowTransactionCommit = Completer<void>();
      final session = sessionBuilder.build();
      final frames = <LiveFrame>[];
      final synchronized = Completer<void>();
      final subscription = live
          .subscribe(
            session,
            LiveSubscription(
              channel: BoardService.cardsChannel,
              afterCursor: 0,
            ),
          )
          .listen((frame) {
            frames.add(frame);
            if (frame.kind == LiveFrameKind.synchronized) {
              synchronized.complete();
            }
          });
      await synchronized.future;

      final command = _execute(
        sessionBuilder,
        _request(commandType: 'board.deferFanout'),
      );
      await publishedInsideTransaction.future;
      await Future<void>.delayed(Duration.zero);
      expect(
        frames.where((frame) => frame.kind == LiveFrameKind.event),
        isEmpty,
      );

      allowTransactionCommit.complete();
      await command;
      await Future<void>.delayed(Duration.zero);
      expect(
        frames.where((frame) => frame.kind == LiveFrameKind.event),
        hasLength(1),
      );

      await subscription.cancel();
      await session.close();
    });

    test(
      'holds the snapshot cursor lock until its application read ends',
      () async {
        final readStarted = Completer<void>();
        final allowRead = Completer<void>();
        final snapshotSession = sessionBuilder.build();
        final publishSession = sessionBuilder.build();
        var publishCompleted = false;

        final snapshot = live.snapshot<String>(
          snapshotSession,
          channel: 'board:snapshot-lock',
          read: (_) async {
            readStarted.complete();
            await allowRead.future;
            return 'snapshot';
          },
        );
        await readStarted.future;
        final publish = live
            .publish(
              publishSession,
              channel: 'board:snapshot-lock',
              eventType: 'test.event',
              payloadJson: '{}',
              mutate: (_) async {},
            )
            .then((event) {
              publishCompleted = true;
              return event;
            });
        await Future<void>.delayed(Duration.zero);
        expect(publishCompleted, isFalse);

        allowRead.complete();
        final value = await snapshot;
        final event = await publish;
        expect(value.cursor, 0);
        expect(event.cursor, 1);

        await snapshotSession.close();
        await publishSession.close();
      },
    );
  });
}

LiveCommandRequest _request({
  required String commandType,
  String channel = BoardService.demoChannel,
  Map<String, Object>? payload,
  String? payloadJson,
}) => LiveCommandRequest(
  commandId: UuidValue.fromString(Uuid().v7()),
  commandType: commandType,
  channel: channel,
  payloadJson: payloadJson ?? jsonEncode(payload ?? const <String, Object>{}),
  anonymousParticipantId: 'integration-client',
);

Future<LiveCommandReceipt> _execute(
  TestSessionBuilder sessionBuilder,
  LiveCommandRequest request,
) async {
  final session = sessionBuilder.build();
  try {
    return LiveEndpoint().command(session, request);
  } finally {
    await session.close();
  }
}

Future<int> _cardCount(TestSessionBuilder sessionBuilder) async {
  final session = sessionBuilder.build();
  try {
    return BoardCard.db.count(
      session,
      where: (table) => table.board.equals(BoardService.demoChannel),
    );
  } finally {
    await session.close();
  }
}

Future<int> _eventCount(TestSessionBuilder sessionBuilder) async {
  final session = sessionBuilder.build();
  try {
    return LiveDurableEvent.db.count(
      session,
      where: (table) => table.channel.equals(BoardService.cardsChannel),
    );
  } finally {
    await session.close();
  }
}

Future<int> _receiptCount(TestSessionBuilder sessionBuilder) async {
  final session = sessionBuilder.build();
  try {
    return LiveCommandReceiptRecord.db.count(session);
  } finally {
    await session.close();
  }
}
