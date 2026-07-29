import 'dart:async';

/// Serializes first-write cursor creation inside this local Serverpod process.
///
/// The database row lock remains the ordering mechanism once a channel exists.
/// An [action] must not try to acquire the same channel again: this lock is
/// deliberately non-reentrant.
class LiveChannelLock {
  final Map<String, Future<void>> _tails = {};

  Future<T> synchronized<T>(String channel, Future<T> Function() action) async {
    final previous = _tails[channel] ?? Future<void>.value();
    final completer = Completer<void>();
    _tails[channel] = completer.future;

    await previous;
    try {
      return await action();
    } finally {
      completer.complete();
      if (identical(_tails[channel], completer.future)) {
        _tails.remove(channel);
      }
    }
  }
}
