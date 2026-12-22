import 'package:supabase_flutter/supabase_flutter.dart';

/// Delivers per-account database alerts while the app is connected to Realtime.
class NotificationRepository {
  NotificationRepository.connected() : _client = Supabase.instance.client;

  final SupabaseClient _client;
  RealtimeChannel? _channel;
  int _subscription = 0;

  Future<void> watch(
    String? userId,
    void Function(String title, String message) onNotification,
  ) async {
    final subscription = ++_subscription;
    final previous = _channel;
    _channel = null;
    if (previous != null) await _client.removeChannel(previous);
    if (userId == null || subscription != _subscription) return;

    _channel = _client
        .channel('account-notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'app_notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            if (subscription != _subscription ||
                _client.auth.currentUser?.id != userId) {
              return;
            }
            final title = payload.newRecord['title'];
            final message = payload.newRecord['message'];
            if (title is String && message is String) {
              onNotification(title, message);
            }
          },
        )
        .subscribe();
  }
}
