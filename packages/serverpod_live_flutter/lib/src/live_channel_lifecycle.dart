import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:serverpod_live_client/serverpod_live_client.dart';

/// Pauses registered live resources in the background and resumes them safely.
class LiveChannelLifecycle with WidgetsBindingObserver {
  /// Starts observing Flutter application lifecycle changes.
  LiveChannelLifecycle() {
    WidgetsBinding.instance.addObserver(this);
  }

  final Set<LiveChannel<dynamic>> _channels = {};
  final Set<LiveCollection<dynamic>> _collections = {};
  final Set<LivePresence> _presence = {};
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

  /// Adds a collection managed by this lifecycle owner.
  void registerCollection<T>(LiveCollection<T> collection) {
    _ensureUsable();
    _collections.add(collection);
  }

  /// Stops managing [collection] without disposing it.
  void unregisterCollection<T>(LiveCollection<T> collection) {
    _collections.remove(collection);
  }

  /// Adds ephemeral presence managed by this lifecycle owner.
  void registerPresence(LivePresence presence) {
    _ensureUsable();
    _presence.add(presence);
  }

  /// Stops managing [presence] without disposing it.
  void unregisterPresence(LivePresence presence) {
    _presence.remove(presence);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    switch (state) {
      case AppLifecycleState.resumed:
        for (final channel in _channels) {
          channel.resume();
        }
        for (final collection in _collections) {
          collection.resume();
        }
        for (final presence in _presence) {
          presence.resume();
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
    await Future.wait([
      ..._channels.map((channel) => channel.dispose()),
      ..._collections.map((collection) => collection.dispose()),
      ..._presence.map((presence) => presence.dispose()),
    ]);
    _channels.clear();
    _collections.clear();
    _presence.clear();
  }

  Future<void> _pauseAll() async {
    await Future.wait([
      ..._channels.map((channel) => channel.pause()),
      ..._collections.map((collection) => collection.pause()),
      ..._presence.map((presence) => presence.pause()),
    ]);
  }

  void _ensureUsable() {
    if (_disposed) {
      throw StateError(
        'A disposed LiveChannelLifecycle cannot register channels.',
      );
    }
  }
}
