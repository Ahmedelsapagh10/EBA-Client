import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/client_notification.dart';

enum NotificationFilter { all, unread }

abstract class NotificationsState {
  const NotificationsState({
    this.items = const [],
    this.filter = NotificationFilter.all,
  });

  final List<ClientNotification> items;
  final NotificationFilter filter;

  int get unreadCount => items.where((item) => !item.isRead).length;

  List<ClientNotification> get visible => filter == NotificationFilter.unread
      ? items.where((item) => !item.isRead).toList()
      : items;
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading({
    super.items = const [],
    super.filter = NotificationFilter.all,
  });
}

class NotificationsLoaded extends NotificationsState {
  const NotificationsLoaded({
    required super.items,
    super.filter = NotificationFilter.all,
  });
}

class NotificationNavigate extends NotificationsLoaded {
  const NotificationNavigate({
    required this.notification,
    this.project,
    required super.items,
    super.filter = NotificationFilter.all,
  });

  final ClientNotification notification;
  final InspectionProject? project;
}

class NotificationsError extends NotificationsState {
  const NotificationsError({
    this.message = 'service_unavailable',
    super.items = const [],
    super.filter = NotificationFilter.all,
  });

  final String message;
}
