import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:collaborative_canvas_client/collaborative_canvas_client.dart';
import 'package:flutter/material.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';

late Client client;
late LiveClient live;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeCanvasClient();

  runApp(const CollaborativeCanvasApp());
}

/// Configures the generated Serverpod client used by the canvas application.
///
/// Tests can call this before mounting the widget tree without starting the
/// application entry point.
void initializeCanvasClient() {
  client = Client(
    'http://localhost:8085/',
    connectionTimeout: const Duration(seconds: 15),
  )..connectivityMonitor = FlutterConnectivityMonitor();
  live = LiveClient(client.modules.serverpod_live);
}

class CollaborativeCanvasApp extends StatelessWidget {
  const CollaborativeCanvasApp({super.key, this.enableLive = true});

  /// Whether the canvas connects its live collection and presence streams.
  final bool enableLive;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Serverpod Live - Collaborative Canvas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF1E293B),
        ),
      ),
      home: CanvasScreen(enableLive: enableLive),
    );
  }
}

enum CanvasTool { select, rectangle, circle, pen }

class CanvasScreen extends StatefulWidget {
  const CanvasScreen({super.key, this.enableLive = true});

  /// Whether the screen starts its live collection and presence streams.
  final bool enableLive;

  @override
  State<CanvasScreen> createState() => _CanvasScreenState();
}

class _CanvasScreenState extends State<CanvasScreen> {
  late final String _myParticipantId;
  late final String _displayName;
  late final Color _myColor;

  LiveCollection<CanvasShape>? _shapesCollection;
  LivePresence? _presence;
  LivePresenceJoin? _presenceJoin;

  CanvasTool _selectedTool = CanvasTool.rectangle;
  Color _selectedColor = const Color(0xFF6366F1);
  List<CanvasShape> _shapes = [];
  Map<String, Map<String, dynamic>> _remoteUsers = {};
  bool _isConnected = true;
  String? _selectedShapeId;
  Offset? _dragStartOffset;
  Offset? _shapeStartOffset;

  List<Offset> _currentStrokePoints = [];
  final List<Map<String, dynamic>> _offlineCommandQueue = [];

  @override
  void initState() {
    super.initState();
    final randomId = Random().nextInt(9999).toString().padLeft(4, '0');
    _myParticipantId = 'user-$randomId';
    _displayName = 'Designer #$randomId';

    final colors = [
      const Color(0xFF6366F1),
      const Color(0xFF10B981),
      const Color(0xFFEC4899),
      const Color(0xFFF59E0B),
      const Color(0xFF3B82F6),
      const Color(0xFF8B5CF6),
    ];
    _myColor = colors[Random().nextInt(colors.length)];

    if (widget.enableLive) {
      _setupLiveCollection();
      _setupPresence();
    }
  }

  void _setupLiveCollection() {
    final shapesCollection = live.collection<CanvasShape>(
      channel: 'canvas:demo:shapes',
      codec: LiveCollectionCodec<CanvasShape>(
        eventType: 'canvas.shapes',
        encode: (mutation) => '',
        decode: (payload) {
          final map = jsonDecode(payload) as Map<String, dynamic>;
          final itemId = map['itemId'] as String;
          if (map['kind'] == 'remove') {
            return LiveCollectionMutation.remove(itemId: itemId);
          }
          final itemMap = map['item'] as Map<String, dynamic>;
          final shape = CanvasShape(
            id: UuidValue.fromString(itemMap['id'] as String),
            canvasId: itemMap['canvasId'] as String,
            type: itemMap['type'] as String,
            x: (itemMap['x'] as num).toDouble(),
            y: (itemMap['y'] as num).toDouble(),
            width: (itemMap['width'] as num).toDouble(),
            height: (itemMap['height'] as num).toDouble(),
            color: itemMap['color'] as int,
            strokePointsJson: itemMap['strokePointsJson'] as String?,
            position: itemMap['position'] as int,
          );
          return LiveCollectionMutation.upsert(
            kind: map['kind'] == 'insert'
                ? LiveCollectionMutationKind.insert
                : LiveCollectionMutationKind.update,
            itemId: itemId,
            item: shape,
          );
        },
      ),
      loadSnapshot: () async {
        final snapshot = await client.canvas.load();
        return LiveCollectionSnapshot(
          items: snapshot.shapes,
          cursor: snapshot.cursor,
        );
      },
      itemId: (shape) => shape.id.toString(),
    );

    _shapesCollection = shapesCollection;
    shapesCollection.changes.listen((shapes) {
      if (mounted) {
        setState(() {
          _shapes = List.from(shapes);
        });
      }
    });

    unawaited(shapesCollection.start());
  }

  void _setupPresence() {
    final presenceJoin = LivePresenceJoin(
      channel: 'canvas:demo',
      participantId: _myParticipantId,
      displayName: _displayName,
      metadataJson: jsonEncode({
        'color': _myColor.toARGB32(),
        'x': 0.0,
        'y': 0.0,
        'tool': _selectedTool.name,
      }),
    );

    _presenceJoin = presenceJoin;
    final presence = LivePresence(
      client.modules.serverpod_live,
      join: presenceJoin,
    );

    _presence = presence;
    presence.changes.listen((participants) {
      if (!mounted) return;
      final remoteMap = <String, Map<String, dynamic>>{};
      for (final p in participants) {
        if (p.id != _myParticipantId) {
          Map<String, dynamic> meta = {};
          if (p.metadataJson != null) {
            try {
              meta = jsonDecode(p.metadataJson!) as Map<String, dynamic>;
            } catch (_) {}
          }
          remoteMap[p.id] = {
            'name': p.displayName,
            'color': meta['color'] ?? 0xFFFFFFFF,
            'x': (meta['x'] as num?)?.toDouble() ?? 0.0,
            'y': (meta['y'] as num?)?.toDouble() ?? 0.0,
            'tool': meta['tool'] ?? 'select',
          };
        }
      }
      setState(() {
        _remoteUsers = remoteMap;
      });
    });

    presence.start();
  }

  void _updatePresenceLocation(Offset position) {
    final presenceJoin = _presenceJoin;
    if (!_isConnected || presenceJoin == null) return;
    presenceJoin.metadataJson = jsonEncode({
      'color': _myColor.toARGB32(),
      'x': position.dx,
      'y': position.dy,
      'tool': _selectedTool.name,
    });
    unawaited(
      client.modules.serverpod_live.live.heartbeatPresence(presenceJoin),
    );
  }

  Future<void> _addShape(
    String type,
    double x,
    double y,
    double width,
    double height, {
    String? strokePointsJson,
  }) async {
    final shapeId = UuidValue.fromString(Uuid().v7()).toString();
    final commandData = {
      'commandType': 'canvas.addShape',
      'id': shapeId,
      'type': type,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'color': _selectedColor.toARGB32(),
      'strokePointsJson': strokePointsJson,
    };

    if (!_isConnected) {
      // Optimistic local draw while offline
      final localShape = CanvasShape(
        id: UuidValue.fromString(shapeId),
        canvasId: 'canvas:demo',
        type: type,
        x: x,
        y: y,
        width: width,
        height: height,
        color: _selectedColor.toARGB32(),
        strokePointsJson: strokePointsJson,
        position: _shapes.length,
      );
      setState(() {
        _shapes.add(localShape);
        _offlineCommandQueue.add(commandData);
      });
      return;
    }

    try {
      await live.command<Map<String, dynamic>>(
        channel: 'canvas:demo',
        codec: LiveCommandCodec<Map<String, dynamic>>(
          commandType: 'canvas.addShape',
          encode: (map) => jsonEncode(map),
        ),
        command: commandData,
        anonymousParticipantId: _myParticipantId,
      );
    } catch (e, st) {
      debugPrint('Error in _addShape: $e\n$st');
    }
  }

  Future<void> _moveShape(String shapeId, double x, double y) async {
    final commandData = {
      'commandType': 'canvas.moveShape',
      'id': shapeId,
      'x': x,
      'y': y,
    };

    if (!_isConnected) {
      final index = _shapes.indexWhere((s) => s.id.toString() == shapeId);
      if (index != -1) {
        setState(() {
          _shapes[index] = _shapes[index].copyWith(x: x, y: y);
          _offlineCommandQueue.add(commandData);
        });
      }
      return;
    }

    try {
      await live.command<Map<String, dynamic>>(
        channel: 'canvas:demo',
        codec: LiveCommandCodec<Map<String, dynamic>>(
          commandType: 'canvas.moveShape',
          encode: (map) => jsonEncode(map),
        ),
        command: commandData,
        anonymousParticipantId: _myParticipantId,
      );
    } catch (e, st) {
      debugPrint('Error in _moveShape: $e\n$st');
    }
  }

  Future<void> _clearCanvas() async {
    if (!_isConnected) {
      setState(() {
        _shapes.clear();
        _offlineCommandQueue.add({'commandType': 'canvas.clearCanvas'});
      });
      return;
    }

    try {
      await live.command<Map<String, dynamic>>(
        channel: 'canvas:demo',
        codec: LiveCommandCodec<Map<String, dynamic>>(
          commandType: 'canvas.clearCanvas',
          encode: (map) => jsonEncode(map),
        ),
        command: {},
        anonymousParticipantId: _myParticipantId,
      );
    } catch (e, st) {
      debugPrint('Error in _clearCanvas: $e\n$st');
    }
  }

  Future<void> _toggleConnection() async {
    final shapesCollection = _shapesCollection;
    final presence = _presence;
    if (shapesCollection == null || presence == null) return;

    final willConnect = !_isConnected;
    setState(() {
      _isConnected = willConnect;
    });

    if (willConnect) {
      // 1. Resume event stream & presence
      shapesCollection.resume();
      presence.resume();

      // 2. Flush offline command queue
      if (_offlineCommandQueue.isNotEmpty) {
        final queue = List<Map<String, dynamic>>.from(_offlineCommandQueue);
        _offlineCommandQueue.clear();

        for (final item in queue) {
          final commandType = item['commandType'] as String;
          try {
            await live.command<Map<String, dynamic>>(
              channel: 'canvas:demo',
              codec: LiveCommandCodec<Map<String, dynamic>>(
                commandType: commandType,
                encode: (map) => jsonEncode(map),
              ),
              command: item,
              anonymousParticipantId: _myParticipantId,
            );
          } catch (e) {
            debugPrint('Failed flushing offline command: $e');
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '⚡ Connected! Replayed offline changes & synced with server.',
            ),
            duration: Duration(seconds: 3),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } else {
      // Pause event stream & presence
      await shapesCollection.pause();
      await presence.pause();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '⏸️ Stream Paused (Offline Mode). Draw freely — changes will sync on resume!',
            ),
            duration: Duration(seconds: 3),
            backgroundColor: Color(0xFFF59E0B),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    unawaited(_shapesCollection?.dispose());
    unawaited(_presence?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MouseRegion(
            onHover: (event) => _updatePresenceLocation(event.localPosition),
            child: GestureDetector(
              onPanStart: (details) {
                _updatePresenceLocation(details.localPosition);
                if (_selectedTool == CanvasTool.pen) {
                  setState(() {
                    _currentStrokePoints = [details.localPosition];
                  });
                } else if (_selectedTool == CanvasTool.select) {
                  final hitShape = _hitTest(details.localPosition);
                  if (hitShape != null) {
                    setState(() {
                      _selectedShapeId = hitShape.id.toString();
                      _dragStartOffset = details.localPosition;
                      _shapeStartOffset = Offset(hitShape.x, hitShape.y);
                    });
                  } else {
                    setState(() {
                      _selectedShapeId = null;
                    });
                  }
                }
              },
              onPanUpdate: (details) {
                _updatePresenceLocation(details.localPosition);
                if (_selectedTool == CanvasTool.pen) {
                  setState(() {
                    _currentStrokePoints.add(details.localPosition);
                  });
                } else if (_selectedTool == CanvasTool.select &&
                    _selectedShapeId != null &&
                    _dragStartOffset != null &&
                    _shapeStartOffset != null) {
                  final delta = details.localPosition - _dragStartOffset!;
                  final newPos = _shapeStartOffset! + delta;
                  final index = _shapes.indexWhere(
                    (s) => s.id.toString() == _selectedShapeId,
                  );
                  if (index != -1) {
                    setState(() {
                      _shapes[index] = _shapes[index].copyWith(
                        x: newPos.dx,
                        y: newPos.dy,
                      );
                    });
                  }
                }
              },
              onPanEnd: (details) async {
                if (_selectedTool == CanvasTool.pen &&
                    _currentStrokePoints.isNotEmpty) {
                  final points = _currentStrokePoints
                      .map((p) => {'x': p.dx, 'y': p.dy})
                      .toList();
                  final jsonPoints = jsonEncode(points);
                  final minX = _currentStrokePoints
                      .map((p) => p.dx)
                      .reduce(min);
                  final minY = _currentStrokePoints
                      .map((p) => p.dy)
                      .reduce(min);
                  final maxX = _currentStrokePoints
                      .map((p) => p.dx)
                      .reduce(max);
                  final maxY = _currentStrokePoints
                      .map((p) => p.dy)
                      .reduce(max);

                  await _addShape(
                    'stroke',
                    minX,
                    minY,
                    max(20, maxX - minX),
                    max(20, maxY - minY),
                    strokePointsJson: jsonPoints,
                  );

                  setState(() {
                    _currentStrokePoints = [];
                  });
                } else if (_selectedTool == CanvasTool.select &&
                    _selectedShapeId != null &&
                    _dragStartOffset != null &&
                    _shapeStartOffset != null) {
                  final hitShape = _shapes.firstWhere(
                    (s) => s.id.toString() == _selectedShapeId,
                  );
                  await _moveShape(_selectedShapeId!, hitShape.x, hitShape.y);
                  setState(() {
                    _dragStartOffset = null;
                    _shapeStartOffset = null;
                  });
                }
              },
              onTapUp: (details) async {
                if (_selectedTool == CanvasTool.rectangle) {
                  await _addShape(
                    'rectangle',
                    details.localPosition.dx - 60,
                    details.localPosition.dy - 40,
                    120,
                    80,
                  );
                } else if (_selectedTool == CanvasTool.circle) {
                  await _addShape(
                    'circle',
                    details.localPosition.dx - 45,
                    details.localPosition.dy - 45,
                    90,
                    90,
                  );
                }
              },
              child: CustomPaint(
                size: Size.infinite,
                painter: CanvasPainter(
                  shapes: _shapes,
                  selectedShapeId: _selectedShapeId,
                  currentStrokePoints: _currentStrokePoints,
                  currentColor: _selectedColor,
                  remoteUsers: _remoteUsers,
                ),
              ),
            ),
          ),
          Positioned(top: 20, left: 20, child: _buildFloatingToolbar()),
          Positioned(top: 20, right: 20, child: _buildUserRoster()),
        ],
      ),
    );
  }

  CanvasShape? _hitTest(Offset point) {
    for (final shape in _shapes.reversed) {
      final rect = Rect.fromLTWH(shape.x, shape.y, shape.width, shape.height);
      if (rect.contains(point)) {
        return shape;
      }
    }
    return null;
  }

  Widget _buildFloatingToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toolButton(
            CanvasTool.select,
            Icons.near_me_rounded,
            'Select / Move',
          ),
          _toolButton(
            CanvasTool.rectangle,
            Icons.rectangle_outlined,
            'Rectangle',
          ),
          _toolButton(CanvasTool.circle, Icons.circle_outlined, 'Circle'),
          _toolButton(CanvasTool.pen, Icons.gesture_rounded, 'Freehand Pen'),
          const VerticalDivider(width: 20, color: Colors.white24),
          Row(
            children: [
              const Color(0xFF6366F1),
              const Color(0xFF10B981),
              const Color(0xFFEC4899),
              const Color(0xFFF59E0B),
              const Color(0xFF3B82F6),
              const Color(0xFF8B5CF6),
              Colors.white,
            ].map((color) => _colorSwatch(color)).toList(),
          ),
          const VerticalDivider(width: 20, color: Colors.white24),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
            tooltip: 'Clear Canvas',
            onPressed: _clearCanvas,
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isConnected
                  ? Colors.amber.shade700
                  : const Color(0xFF059669),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(_isConnected ? Icons.pause : Icons.play_arrow),
            label: Text(_isConnected ? 'Pause Stream' : 'Resume Stream'),
            onPressed: _toggleConnection,
          ),
        ],
      ),
    );
  }

  Widget _toolButton(CanvasTool tool, IconData icon, String tooltip) {
    final isSelected = _selectedTool == tool;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => setState(() => _selectedTool = tool),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF6366F1) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isSelected ? Colors.white : Colors.white60,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _colorSwatch(Color color) {
    final isSelected = _selectedColor.toARGB32() == color.toARGB32();
    return GestureDetector(
      onTap: () => setState(() => _selectedColor = color),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2.5,
          ),
        ),
      ),
    );
  }

  Widget _buildUserRoster() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _isConnected ? Colors.greenAccent : Colors.amberAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _isConnected ? 'Live Sync' : 'Paused (Offline)',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              _userAvatar(_displayName, _myColor, isMe: true),
              ..._remoteUsers.entries.map((e) {
                final colorVal = e.value['color'] as int;
                return _userAvatar(e.value['name'] as String, Color(colorVal));
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _userAvatar(String name, Color color, {bool isMe = false}) {
    return Tooltip(
      message: isMe ? '$name (You)' : name,
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isMe ? Colors.white : Colors.black26,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            name.substring(0, 1).toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class CanvasPainter extends CustomPainter {
  final List<CanvasShape> shapes;
  final String? selectedShapeId;
  final List<Offset> currentStrokePoints;
  final Color currentColor;
  final Map<String, Map<String, dynamic>> remoteUsers;

  CanvasPainter({
    required this.shapes,
    required this.selectedShapeId,
    required this.currentStrokePoints,
    required this.currentColor,
    required this.remoteUsers,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.5;

    for (double x = 0; x < size.width; x += 30) {
      for (double y = 0; y < size.height; y += 30) {
        canvas.drawCircle(Offset(x, y), 1.0, gridPaint);
      }
    }

    for (final shape in shapes) {
      final isSelected = shape.id.toString() == selectedShapeId;
      final paint = Paint()
        ..color = Color(shape.color)
        ..style = shape.type == 'stroke'
            ? PaintingStyle.stroke
            : PaintingStyle.fill
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      if (shape.type == 'rectangle') {
        final rect = Rect.fromLTWH(shape.x, shape.y, shape.width, shape.height);
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
        canvas.drawRRect(rrect, paint);

        if (isSelected) {
          final selectPaint = Paint()
            ..color = const Color(0xFF6366F1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawRRect(rrect.inflate(4), selectPaint);
        }
      } else if (shape.type == 'circle') {
        final center = Offset(
          shape.x + shape.width / 2,
          shape.y + shape.height / 2,
        );
        canvas.drawCircle(center, shape.width / 2, paint);

        if (isSelected) {
          final selectPaint = Paint()
            ..color = const Color(0xFF6366F1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0;
          canvas.drawCircle(center, (shape.width / 2) + 4, selectPaint);
        }
      } else if (shape.type == 'stroke' && shape.strokePointsJson != null) {
        try {
          final rawPoints = jsonDecode(shape.strokePointsJson!) as List;
          if (rawPoints.length > 1) {
            final path = Path();
            path.moveTo(
              (rawPoints[0]['x'] as num).toDouble(),
              (rawPoints[0]['y'] as num).toDouble(),
            );
            for (int i = 1; i < rawPoints.length; i++) {
              path.lineTo(
                (rawPoints[i]['x'] as num).toDouble(),
                (rawPoints[i]['y'] as num).toDouble(),
              );
            }
            canvas.drawPath(path, paint);
          }
        } catch (_) {}
      }
    }

    if (currentStrokePoints.length > 1) {
      final strokePaint = Paint()
        ..color = currentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      final path = Path();
      path.moveTo(currentStrokePoints[0].dx, currentStrokePoints[0].dy);
      for (int i = 1; i < currentStrokePoints.length; i++) {
        path.lineTo(currentStrokePoints[i].dx, currentStrokePoints[i].dy);
      }
      canvas.drawPath(path, strokePaint);
    }

    remoteUsers.forEach((id, data) {
      final x = data['x'] as double;
      final y = data['y'] as double;
      final name = data['name'] as String;
      final color = Color(data['color'] as int);

      final cursorPaint = Paint()..color = color;
      final cursorPath = Path()
        ..moveTo(x, y)
        ..lineTo(x + 14, y + 14)
        ..lineTo(x + 5, y + 15)
        ..close();
      canvas.drawPath(cursorPath, cursorPaint);

      final textSpan = TextSpan(
        text: ' $name ',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      final pillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x + 12,
          y + 16,
          textPainter.width + 8,
          textPainter.height + 4,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(pillRect, cursorPaint);
      textPainter.paint(canvas, Offset(x + 16, y + 18));
    });
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) => true;
}
