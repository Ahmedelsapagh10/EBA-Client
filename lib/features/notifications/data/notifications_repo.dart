import '../../../core/api/end_points.dart';
import 'model/client_notification.dart';

class NotificationsRepo {
  Future<List<ClientNotification>> getNotifications(String language) async =>
      throw EndPoints.notifications.unavailable;

  Future<void> setReadStatus(
    String notificationId, {
    required bool isRead,
  }) async => throw EndPoints.setNotificationRead.unavailable;

  Future<void> markAllAsRead() async =>
      throw EndPoints.markAllNotificationsRead.unavailable;

  void reset() {}
}
