import '../../../core/network/api_client.dart';
import '../domain/notification_entity.dart';

class NotificationsRepository {
  NotificationsRepository(this._api);
  final ApiClient _api;

  Future<List<NotificationEntity>> fetchNotifications({bool unreadOnly = false}) async {
    final resp = await _api.get(
      '/notifications',
      query: {
        'limit': 30,
        if (unreadOnly) 'unread_only': true,
      },
    );
    final list = resp['data'] as List<dynamic>? ?? const [];
    return list.map((e) => NotificationEntity.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<int> fetchUnreadCount() async {
    final resp = await _api.get('/notifications/unread-count');
    final data = resp['data'] as Map<String, dynamic>? ?? const {};
    return (data['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<void> markRead(String id) async {
    await _api.post('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _api.post('/notifications/read-all');
  }

  Future<void> deleteNotification(String id) async {
    await _api.delete('/notifications/$id');
  }

  /// Ready to pass token from `FirebaseMessaging.instance.getToken()` once
  /// native `google-services.json` / `GoogleService-Info.plist` are configured.
  Future<void> registerFcmToken({
    required String fcmToken,
    required String platform,
    String? deviceName,
  }) async {
    await _api.post(
      '/notifications/devices',
      data: {
        'fcm_token': fcmToken,
        'platform': platform,
        if (deviceName != null) 'device_name': deviceName,
      },
    );
  }

  Future<Map<String, bool>> fetchPreferences() async {
    final resp = await _api.get('/notifications/preferences');
    final data = resp['data'] as Map<String, dynamic>? ?? const {};
    return data.map((k, v) => MapEntry(k, v == true));
  }

  Future<void> updatePreference(String key, bool value) async {
    await _api.patch('/notifications/preferences', data: {key: value});
  }

  Future<void> sendTestNotification({required String title, required String body}) async {
    await _api.post(
      '/notifications/test',
      data: {'title': title, 'body': body},
    );
  }
}
