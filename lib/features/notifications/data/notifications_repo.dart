import '../../../core/api/base_api_consumer.dart';
import '../../../core/api/end_points.dart';
import '../../../core/error/exceptions.dart';
import 'model/client_notification.dart';

class NotificationsRepo {
  NotificationsRepo({BaseApiConsumer? api}) : _api = api;

  final BaseApiConsumer? _api;

  bool get hasApi => _api != null;

  Future<List<ClientNotification>> getNotifications(String language) async {
    final api = _api;
    if (api == null) throw EndPoints.notifications.unavailable;

    final response = await api.get(EndPoints.notifications.url);
    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }

    final rawList = _extractList(response['data']);
    if (rawList == null) {
      throw const FetchDataException();
    }

    return rawList
        .whereType<Map>()
        .map(
          (item) => ClientNotification.fromJson(
            item is Map<String, dynamic>
                ? item
                : Map<String, dynamic>.from(item),
            language: language,
          ),
        )
        .toList();
  }

  Future<int> getUnreadCount(String language) async {
    final api = _api;
    if (api == null) {
      final items = await getNotifications(language);
      return items.where((item) => !item.isRead).length;
    }

    final response = await api.get(EndPoints.unreadNotificationsCount.url);
    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }
    return _parseUnreadCount(response);
  }

  Future<void> setReadStatus(
    String notificationId, {
    required bool isRead,
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.setNotificationRead.unavailable;

    final parsedId = int.tryParse(notificationId.trim()) ?? notificationId;
    final response = await api.post(
      EndPoints.setNotificationRead.url,
      body: {'notification_id': parsedId, 'is_read': isRead ? 1 : 0},
      formDataIsEnabled: true,
    );
    if (response is Map && response['success'] == false) {
      throw FetchDataException(response['message']?.toString());
    }
  }

  Future<void> markAllAsRead() async =>
      throw EndPoints.markAllNotificationsRead.unavailable;

  void reset() {}

  static List<dynamic>? _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) {
      return data['data'] as List;
    }
    return null;
  }

  static int _parseUnreadCount(Map<dynamic, dynamic> response) {
    final data = response['data'];
    if (data is num) return data.toInt();
    if (data is String) {
      final parsed = int.tryParse(data.trim());
      if (parsed != null) return parsed;
    }
    if (data is List) return data.length;
    if (data is Map) {
      for (final key in [
        'count',
        'unread_count',
        'un_read_count',
        'unread',
        'total',
      ]) {
        final raw = data[key];
        if (raw is num) return raw.toInt();
        if (raw is String) {
          final parsed = int.tryParse(raw.trim());
          if (parsed != null) return parsed;
        }
      }
      if (data['data'] is List) return (data['data'] as List).length;
    }
    for (final key in ['count', 'unread_count', 'un_read_count']) {
      final raw = response[key];
      if (raw is num) return raw.toInt();
      if (raw is String) {
        final parsed = int.tryParse(raw.trim());
        if (parsed != null) return parsed;
      }
    }
    return 0;
  }
}
