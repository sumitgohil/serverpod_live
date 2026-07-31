import 'package:serverpod/serverpod.dart';
import 'package:serverpod_live_server/serverpod_live_server.dart'
    hide Endpoints, Protocol;

import 'src/canvas/canvas_service.dart';
import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';

/// Starts the Collaborative Canvas Serverpod server.
void run(List<String> args) async {
  final pod = Serverpod(args, Protocol(), Endpoints());

  final live = LiveServer.initialize(
    pod,
    authorize: (session, channel) async =>
        channel == CanvasService.demoChannel ||
        channel == CanvasService.shapesChannel,
  );

  CanvasService().registerCommands(live);

  await pod.start();
}
