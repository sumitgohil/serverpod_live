import 'dart:async';

import '../generated/protocol.dart';

/// Tracks local subscribers and delays live frames until replay has completed.
class LiveConnectionRegistry {
  final Map<String, Set<LiveSubscriber>> _subscribers = {};

  /// Adds a subscriber in replay mode.
  LiveSubscriber add(String channel) {
    final subscriber = LiveSubscriber();
    _subscribers.putIfAbsent(channel, () => {}).add(subscriber);
    return subscriber;
  }

  /// Removes a subscriber and closes its stream.
  Future<void> remove(String channel, LiveSubscriber subscriber) {
    final subscribers = _subscribers[channel];
    subscribers?.remove(subscriber);
    if (subscribers != null && subscribers.isEmpty) {
      _subscribers.remove(channel);
    }
    // A stream cancellation invokes the enclosing async generator's finally
    // block. Awaiting close here can then wait on that same cancellation.
    unawaited(subscriber.close());
    return Future<void>.value();
  }

  /// Delivers a committed event to all local subscribers of its channel.
  void publish(LiveEvent event) {
    for (final subscriber in List<LiveSubscriber>.from(
      _subscribers[event.channel] ?? const {},
    )) {
      subscriber.addEvent(event);
    }
  }
}

class LiveSubscriber {
  final StreamController<LiveFrame> controller = StreamController(sync: true);
  final List<LiveFrame> _pending = [];
  var _ready = false;

  void addEvent(LiveEvent event) {
    _add(LiveFrame(kind: LiveFrameKind.event, event: event));
  }

  void addReplay(LiveEvent event) {
    if (controller.isClosed) return;
    controller.add(LiveFrame(kind: LiveFrameKind.event, event: event));
  }

  /// Drops queued live frames that are covered by durable replay.
  void discardPendingThrough(int cursor) {
    _pending.removeWhere(
      (frame) =>
          frame.kind == LiveFrameKind.event &&
          (frame.event?.cursor ?? 0) <= cursor,
    );
  }

  void synchronized(int cursor) {
    if (controller.isClosed) return;
    controller.add(
      LiveFrame(kind: LiveFrameKind.synchronized, cursor: cursor),
    );
    _ready = true;
    for (final frame in _pending) {
      controller.add(frame);
    }
    _pending.clear();
  }

  void resyncRequired(String message) {
    if (controller.isClosed) return;
    controller.add(
      LiveFrame(kind: LiveFrameKind.resyncRequired, message: message),
    );
    unawaited(controller.close());
  }

  void authorizationDenied() {
    if (controller.isClosed) return;
    controller.add(LiveFrame(kind: LiveFrameKind.authorizationDenied));
    unawaited(controller.close());
  }

  void _add(LiveFrame frame) {
    if (controller.isClosed) return;
    if (_ready) {
      controller.add(frame);
    } else {
      _pending.add(frame);
    }
  }

  Future<void> close() => controller.close();
}
