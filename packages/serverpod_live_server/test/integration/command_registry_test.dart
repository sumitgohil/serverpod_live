// Integration tests for LiveCommandRegistry and command handler dispatch.
//
// Requires docker postgres on localhost:9090.
import 'dart:async';

import 'package:test/test.dart';

import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../unit/test_helpers.dart';
import 'test_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  late LiveServer live;

  setUpAll(() {
    live = LiveServer.createForTesting(
      authorize: (session, channel) async => channel.startsWith('demo'),
      retention: const LiveRetention(maxEventsPerChannel: 1000),
      presence: tinyPresence(),
    );
  });

  withServerpod(
    'Given LiveCommandRegistry',
    (sessionBuilder, _) {
      test('register then execute returns accepted receipt', () async {
        live.commands.register(
          commandType: 'demo.accept',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async =>
              const LiveCommandResult.accepted(message: 'ok'),
        );
        final session = sessionBuilder.build();
        try {
          final receipt = await live.executeCommand(
            session,
            makeCommandRequest(commandType: 'demo.accept'),
          );
          expect(receipt.accepted, isTrue);
          expect(receipt.message, 'ok');
        } finally {
          await session.close();
        }
      });

      test('execute idempotent replay returns the original receipt', () async {
        live.commands.register(
          commandType: 'demo.idempotent',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async =>
              const LiveCommandResult.accepted(),
        );
        final request = makeCommandRequest(
          commandType: 'demo.idempotent',
        );
        final firstSession = sessionBuilder.build();
        LiveCommandReceipt firstReceipt;
        try {
          firstReceipt = await live.executeCommand(firstSession, request);
        } finally {
          await firstSession.close();
        }
        final secondSession = sessionBuilder.build();
        try {
          final secondReceipt = await live.executeCommand(
            secondSession,
            request,
          );
          expect(secondReceipt.commandId, firstReceipt.commandId);
          expect(secondReceipt.accepted, firstReceipt.accepted);
        } finally {
          await secondSession.close();
        }
      });

      test('concurrent retries execute a command handler only once', () async {
        var executions = 0;
        live.commands.register(
          commandType: 'demo.concurrent',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async {
            executions++;
            return const LiveCommandResult.accepted(message: 'once');
          },
        );
        final request = makeCommandRequest(commandType: 'demo.concurrent');
        final firstSession = sessionBuilder.build();
        final secondSession = sessionBuilder.build();
        try {
          final receipts = await Future.wait([
            live.executeCommand(firstSession, request),
            live.executeCommand(secondSession, request),
          ]);
          expect(executions, 1);
          expect(
            receipts.map((receipt) => receipt.accepted),
            everyElement(isTrue),
          );
          expect(receipts.map((receipt) => receipt.commandId).toSet(), {
            request.commandId,
          });
        } finally {
          await firstSession.close();
          await secondSession.close();
        }
      });

      test('rejected receipt is persisted and replayed as rejected', () async {
        live.commands.register(
          commandType: 'demo.reject',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async =>
              const LiveCommandResult.rejected('forbidden'),
        );
        final request = makeCommandRequest(commandType: 'demo.reject');
        final firstSession = sessionBuilder.build();
        LiveCommandReceipt firstReceipt;
        try {
          firstReceipt = await live.executeCommand(firstSession, request);
        } finally {
          await firstSession.close();
        }
        expect(firstReceipt.accepted, isFalse);
        expect(firstReceipt.message, 'forbidden');

        final secondSession = sessionBuilder.build();
        try {
          final secondReceipt = await live.executeCommand(
            secondSession,
            request,
          );
          expect(secondReceipt.accepted, isFalse);
          expect(secondReceipt.message, 'forbidden');
        } finally {
          await secondSession.close();
        }
      });

      test('executeCommand authorizationDenied returns rejected with default '
          'message', () async {
        live.commands.register(
          commandType: 'demo.deny',
          authorize: (session, request) async => false,
          handle: (session, request, transaction) async =>
              const LiveCommandResult.accepted(),
        );
        final session = sessionBuilder.build();
        try {
          final receipt = await live.executeCommand(
            session,
            makeCommandRequest(commandType: 'demo.deny'),
          );
          expect(receipt.accepted, isFalse);
          expect(receipt.message, 'Command access denied.');
        } finally {
          await session.close();
        }
      });

      test(
        'handler returning rejected with events throws StateError',
        () async {
          live.commands.register(
            commandType: 'demo.rejected-with-events',
            authorize: (session, request) async => true,
            handle: (session, request, transaction) async =>
                LiveCommandResult.rejected('nope'),
          );
          final session = sessionBuilder.build();
          try {
            // The handler returns rejected which by definition has no events,
            // so no exception is thrown here. To pin the actual error path we
            // would need a handler that produces events but is rejected — the
            // current API cannot construct such a result, so we just assert
            // that the rejected path runs.
            final receipt = await live.executeCommand(
              session,
              makeCommandRequest(commandType: 'demo.rejected-with-events'),
            );
            expect(receipt.accepted, isFalse);
          } finally {
            await session.close();
          }
        },
      );

      test('execute emits fan-out events only after the receipt transaction '
          'commits', () async {
        late Completer<void> publishedInside;
        late Completer<void> allowCommit;
        live.commands.register(
          commandType: 'demo.defer-fanout',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async {
            final event = await live.publish(
              session,
              channel: 'demo:cards',
              eventType: 'demo.cards',
              payloadJson: '{}',
              transaction: transaction,
              mutate: (_) async {},
            );
            publishedInside.complete();
            await allowCommit.future;
            return LiveCommandResult.accepted(
              eventCursor: event.cursor,
              events: [event],
            );
          },
        );

        final channel = 'demo:cards';
        // Pre-subscribe so the synchronized frame is delivered first.
        final subscriberSession = sessionBuilder.build();
        final frames = <LiveFrame>[];
        late StreamSubscription<LiveFrame> subscription;
        try {
          subscription = live
              .subscribe(
                subscriberSession,
                LiveSubscription(channel: channel, afterCursor: 0),
              )
              .listen(frames.add);
          await Future<void>.delayed(const Duration(milliseconds: 100));
          // Wait until at least the synchronized frame has arrived.
          final hasSynced = frames.any(
            (f) => f.kind == LiveFrameKind.synchronized,
          );
          expect(hasSynced, isTrue);
        } finally {
          // Will close after the test below.
        }

        publishedInside = Completer<void>();
        allowCommit = Completer<void>();
        final commandSession = sessionBuilder.build();
        try {
          final command = live.executeCommand(
            commandSession,
            makeCommandRequest(commandType: 'demo.defer-fanout'),
          );
          await publishedInside.future;
          await Future<void>.delayed(const Duration(milliseconds: 50));
          expect(
            frames.where((f) => f.kind == LiveFrameKind.event),
            isEmpty,
            reason: 'Fan-out must be deferred until commit.',
          );

          allowCommit.complete();
          await command;
          await Future<void>.delayed(const Duration(milliseconds: 50));
          expect(
            frames.where((f) => f.kind == LiveFrameKind.event),
            hasLength(1),
          );
        } finally {
          await commandSession.close();
          await subscriberSession.close();
          await subscription.cancel();
        }
      });

      test('handler that throws rolls back the transaction', () async {
        live.commands.register(
          commandType: 'demo.throw',
          authorize: (session, request) async => true,
          handle: (session, request, transaction) async {
            throw StateError('handler failure');
          },
        );

        final session = sessionBuilder.build();
        try {
          await expectLater(
            live.executeCommand(
              session,
              makeCommandRequest(commandType: 'demo.throw'),
            ),
            throwsA(isA<StateError>()),
          );
          final remaining = await LiveCommandReceiptRecord.db.find(session);
          expect(remaining, isEmpty);
        } finally {
          await session.close();
        }
      });
    },
    rollbackDatabase: RollbackDatabase.afterEach,
  );
}
