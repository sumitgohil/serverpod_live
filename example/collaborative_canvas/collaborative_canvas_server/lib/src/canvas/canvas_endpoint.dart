import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'canvas_service.dart';

/// Endpoint providing initial snapshot loading for the collaborative canvas.
class CanvasEndpoint extends Endpoint {
  /// Loads the initial list of canvas shapes and the channel cursor.
  Future<CanvasSnapshot> load(Session session) async {
    return CanvasService().load(session);
  }
}
