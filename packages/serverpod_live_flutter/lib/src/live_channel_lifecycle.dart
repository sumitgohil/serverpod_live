import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';

/// Pauses registered live channels in the background and resumes them safely.
class LiveChannelLifecycle with WidgetsBindingObserver {
  /// Starts observing Flutter application lifecycle changes.
  LiveChannelLifecycle() {
    WidgetsBinding.instance.addObserver(this);
  }

  final Set<LiveChannel<dynamic>> _channels = {};
  bool _disposed = false;

  /// Adds a channel managed by this lifecycle owner.
  void register<T>(LiveChannel<T> channel) {
    _ensureUsable();
    _channels.add(channel);
  }

  /// Stops managing [channel] without disposing it.
  void unregister<T>(LiveChannel<T> channel) {
    _channels.remove(channel);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    switch (state) {
      case AppLifecycleState.resumed:
        for (final channel in _channels) {
          channel.resume();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        unawaited(_pauseAll());
    }
  }

  /// Disposes every registered channel and removes the Flutter observer.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    await Future.wait(_channels.map((channel) => channel.dispose()));
    _channels.clear();
  }

  Future<void> _pauseAll() async {
    await Future.wait(_channels.map((channel) => channel.pause()));
  }

  void _ensureUsable() {
    if (_disposed) {
      throw StateError(
        'A disposed LiveChannelLifecycle cannot register channels.',
      );
    }
  }
}
