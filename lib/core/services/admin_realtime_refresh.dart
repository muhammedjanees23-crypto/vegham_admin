import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

enum AdminRealtimeStatus { connecting, live, disconnected }

/// An event is just a signal to reload with the authenticated Supabase client.
/// Never trust a change payload to grant access or modify visible records.
class AdminRealtimeRefresh {
  AdminRealtimeRefresh({
    required SupabaseClient client,
    required this.name,
    required this.tables,
    required this.canRefresh,
    required this.onRefresh,
    required this.onStatus,
  }) : _client = client;

  final SupabaseClient _client;
  final String name;
  final List<String> tables;
  final bool Function() canRefresh;
  final Future<void> Function() onRefresh;
  final void Function(AdminRealtimeStatus) onStatus;

  RealtimeChannel? _channel;
  Timer? _timer;
  bool _dirty = false;
  bool _running = false;
  bool _closed = false;
  static int _sequence = 0;

  void start() {
    if (_closed || _channel != null) return;
    onStatus(AdminRealtimeStatus.connecting);
    try {
      final channel = _client.channel('admin-$name-${++_sequence}');
      _channel = channel;
      for (final table in tables) {
        channel.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          callback: (_) => _signal(),
        );
      }
      channel.subscribe((status, error) {
        if (_closed) return;
        if (status == RealtimeSubscribeStatus.subscribed) {
          onStatus(AdminRealtimeStatus.live);
          // Catch any changes missed before initial subscribe or reconnect.
          _signal();
        } else {
          onStatus(AdminRealtimeStatus.disconnected);
        }
      });
    } catch (_) {
      if (!_closed) onStatus(AdminRealtimeStatus.disconnected);
    }
  }

  void _signal() {
    if (_closed) return;
    _dirty = true;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 600), () {
      unawaited(_drain());
    });
  }

  Future<void> _drain() async {
    if (_closed || !_dirty) return;
    if (_running || !canRefresh()) {
      _schedule();
      return;
    }
    _running = true;
    _dirty = false;
    try {
      await onRefresh();
    } catch (_) {
      // The ViewModel owns request error and retry feedback.
    } finally {
      _running = false;
      if (!_closed && _dirty) _schedule();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _dirty = false;
    _timer?.cancel();
    final channel = _channel;
    _channel = null;
    if (channel != null) {
      try {
        await _client.removeChannel(channel);
      } catch (_) {
        // The SDK/server also cleans up a disconnected client.
      }
    }
  }
}

String adminRealtimeLabel(AdminRealtimeStatus status) => switch (status) {
      AdminRealtimeStatus.connecting => 'Connecting live updates…',
      AdminRealtimeStatus.live => 'Live updates connected',
      AdminRealtimeStatus.disconnected => 'Live updates disconnected · refresh manually',
    };
