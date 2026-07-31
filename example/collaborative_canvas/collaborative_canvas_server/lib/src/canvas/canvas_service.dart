import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import '../generated/protocol.dart';

/// Service managing collaborative canvas shape mutations and command handlers.
class CanvasService {
  /// Public canvas channel.
  static const demoChannel = 'canvas:demo';

  /// Durable collection channel for shape events.
  static const shapesChannel = 'canvas:demo:shapes';

  /// Event type for canvas shapes collection mutations.
  static const shapesEventType = 'canvas.shapes';

  /// Registers command handlers with the LiveServer instance.
  void registerCommands(LiveServer live) {
    live.commands
      ..register(
        commandType: 'canvas.addShape',
        authorize: _authorize,
        handle: _addShape,
      )
      ..register(
        commandType: 'canvas.moveShape',
        authorize: _authorize,
        handle: _moveShape,
      )
      ..register(
        commandType: 'canvas.deleteShape',
        authorize: _authorize,
        handle: _deleteShape,
      )
      ..register(
        commandType: 'canvas.clearCanvas',
        authorize: _authorize,
        handle: _clearCanvas,
      );
  }

  /// Loads all canvas shapes alongside the current durable cursor.
  Future<CanvasSnapshot> load(Session session) async {
    final snapshot = await LiveServer.instance.snapshot(
      session,
      channel: shapesChannel,
      read: (transaction) => CanvasShape.db.find(
        session,
        where: (table) => table.canvasId.equals(demoChannel),
        orderBy: (table) => table.position,
        transaction: transaction,
      ),
    );
    return CanvasSnapshot(shapes: snapshot.value, cursor: snapshot.cursor);
  }

  Future<bool> _authorize(Session session, LiveCommandRequest request) async =>
      request.channel == demoChannel;

  Future<LiveCommandResult> _addShape(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final payload = _payload(request);
    if (payload == null) {
      return const LiveCommandResult.rejected('Invalid JSON payload.');
    }

    final type = payload['type'] as String? ?? 'rectangle';
    final x = (payload['x'] as num?)?.toDouble() ?? 100.0;
    final y = (payload['y'] as num?)?.toDouble() ?? 100.0;
    final width = (payload['width'] as num?)?.toDouble() ?? 120.0;
    final height = (payload['height'] as num?)?.toDouble() ?? 80.0;
    final color = (payload['color'] as int?) ?? 0xFF2196F3;
    final strokePointsJson = payload['strokePointsJson'] as String?;

    final shapes = await CanvasShape.db.find(
      session,
      where: (table) => table.canvasId.equals(demoChannel),
      transaction: transaction,
    );

    final shape = CanvasShape(
      id: UuidValue.fromString(Uuid().v7()),
      canvasId: demoChannel,
      type: type,
      x: x,
      y: y,
      width: width,
      height: height,
      color: color,
      strokePointsJson: strokePointsJson,
      position: _nextPosition(shapes),
    );

    late CanvasShape inserted;
    final event = await LiveServer.instance.publish(
      session,
      channel: shapesChannel,
      eventType: shapesEventType,
      payloadJson: _mutationJson('insert', shape),
      mutate: (tx) async {
        inserted = await CanvasShape.db.insertRow(
          session,
          shape,
          transaction: tx,
        );
      },
      transaction: transaction,
    );

    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [
        event.copyWith(
          payloadJson: _mutationJson('insert', inserted),
        ),
      ],
    );
  }

  Future<LiveCommandResult> _moveShape(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final payload = _payload(request);
    if (payload == null) {
      return const LiveCommandResult.rejected('Invalid payload.');
    }
    final idStr = payload['id'] as String?;
    if (idStr == null) {
      return const LiveCommandResult.rejected('Shape id is required.');
    }
    final id = UuidValue.fromString(idStr);
    final shape = await CanvasShape.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (shape == null) {
      return const LiveCommandResult.rejected('Shape not found.');
    }

    final newX = (payload['x'] as num?)?.toDouble() ?? shape.x;
    final newY = (payload['y'] as num?)?.toDouble() ?? shape.y;

    final updated = shape.copyWith(x: newX, y: newY);

    late CanvasShape saved;
    final event = await LiveServer.instance.publish(
      session,
      channel: shapesChannel,
      eventType: shapesEventType,
      payloadJson: _mutationJson('update', updated),
      mutate: (tx) async {
        saved = await CanvasShape.db.updateRow(
          session,
          updated,
          transaction: tx,
        );
      },
      transaction: transaction,
    );

    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [
        event.copyWith(
          payloadJson: _mutationJson('update', saved),
        ),
      ],
    );
  }

  Future<LiveCommandResult> _deleteShape(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final payload = _payload(request);
    final idStr = payload?['id'] as String?;
    if (idStr == null) {
      return const LiveCommandResult.rejected('Shape id is required.');
    }
    final id = UuidValue.fromString(idStr);
    final shape = await CanvasShape.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (shape == null) {
      return const LiveCommandResult.rejected('Shape not found.');
    }

    final event = await LiveServer.instance.publish(
      session,
      channel: shapesChannel,
      eventType: shapesEventType,
      payloadJson: jsonEncode({'kind': 'remove', 'itemId': id.toString()}),
      mutate: (tx) async {
        await CanvasShape.db.deleteRow(
          session,
          shape,
          transaction: tx,
        );
      },
      transaction: transaction,
    );

    return LiveCommandResult.accepted(
      eventCursor: event.cursor,
      events: [event],
    );
  }

  Future<LiveCommandResult> _clearCanvas(
    Session session,
    LiveCommandRequest request,
    Transaction transaction,
  ) async {
    final shapes = await CanvasShape.db.find(
      session,
      where: (table) => table.canvasId.equals(demoChannel),
      transaction: transaction,
    );

    final events = <LiveEvent>[];
    for (final shape in shapes) {
      final event = await LiveServer.instance.publish(
        session,
        channel: shapesChannel,
        eventType: shapesEventType,
        payloadJson: jsonEncode({'kind': 'remove', 'itemId': shape.id.toString()}),
        mutate: (tx) async {
          await CanvasShape.db.deleteRow(
            session,
            shape,
            transaction: tx,
          );
        },
        transaction: transaction,
      );
      events.add(event);
    }

    return LiveCommandResult.accepted(
      eventCursor: events.isNotEmpty ? events.last.cursor : 0,
      events: events,
    );
  }

  Map<String, dynamic>? _payload(LiveCommandRequest request) {
    try {
      final val = jsonDecode(request.payloadJson);
      return val is Map<String, dynamic> ? val : null;
    } on FormatException {
      return null;
    }
  }

  int _nextPosition(List<CanvasShape> shapes) =>
      shapes.fold(-1, (pos, shape) => max(pos, shape.position)) + 1;

  String _mutationJson(String kind, CanvasShape shape) => jsonEncode({
        'kind': kind,
        'itemId': shape.id.toString(),
        'item': {
          'id': shape.id.toString(),
          'canvasId': shape.canvasId,
          'type': shape.type,
          'x': shape.x,
          'y': shape.y,
          'width': shape.width,
          'height': shape.height,
          'color': shape.color,
          'strokePointsJson': shape.strokePointsJson,
          'position': shape.position,
        },
      });
}
