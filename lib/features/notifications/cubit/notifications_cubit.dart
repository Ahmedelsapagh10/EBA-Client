import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../data/model/client_notification.dart';
import '../data/notifications_repo.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo) : super(const NotificationsInitial());

  final NotificationsRepo _repo;
  int _generation = 0;
  final Set<String> _updatingIds = {};
  bool _markingAll = false;

  Future<void> load(String language) async {
    final id = ++_generation;
    emit(NotificationsLoading(items: state.items, filter: state.filter));
    try {
      final items = await _repo.getNotifications(language);
      if (isClosed || id != _generation) return;
      emit(NotificationsLoaded(items: items, filter: state.filter));
    } on ServerException {
      if (isClosed || id != _generation) return;
      emit(NotificationsError(items: state.items, filter: state.filter));
    }
  }

  void setFilter(NotificationFilter filter) {
    final current = state;
    if (current is NotificationsLoading) {
      emit(NotificationsLoading(items: current.items, filter: filter));
    } else if (current is NotificationsError) {
      emit(
        NotificationsError(
          message: current.message,
          items: current.items,
          filter: filter,
        ),
      );
    } else {
      emit(NotificationsLoaded(items: current.items, filter: filter));
    }
  }

  Future<void> toggleRead(ClientNotification target) =>
      setRead(target, isRead: !target.isRead);

  Future<void> setRead(
    ClientNotification target, {
    required bool isRead,
  }) async {
    if (_updatingIds.contains(target.id) || target.isRead == isRead) return;
    _updatingIds.add(target.id);
    final updated = [
      for (final item in state.items)
        if (item.id == target.id) item.copyWith(isRead: isRead) else item,
    ];
    emit(NotificationsLoaded(items: updated, filter: state.filter));
    try {
      await _repo.setReadStatus(target.id, isRead: isRead);
    } on ServerException {
      if (isClosed) return;
      final rolledBack = [
        for (final item in state.items)
          if (item.id == target.id)
            item.copyWith(isRead: target.isRead)
          else
            item,
      ];
      emit(NotificationsError(items: rolledBack, filter: state.filter));
    } finally {
      _updatingIds.remove(target.id);
    }
  }

  Future<void> openNotification(ClientNotification target) async {
    if (target.isRead) {
      emit(
        NotificationNavigate(
          notification: target,
          items: state.items,
          filter: state.filter,
        ),
      );
      return;
    }
    if (_updatingIds.contains(target.id)) return;
    _updatingIds.add(target.id);
    final readTarget = target.copyWith(isRead: true);
    final updated = [
      for (final item in state.items)
        if (item.id == target.id) readTarget else item,
    ];
    emit(NotificationsLoaded(items: updated, filter: state.filter));
    try {
      await _repo.setReadStatus(target.id, isRead: true);
      if (isClosed) return;
      emit(
        NotificationNavigate(
          notification: readTarget,
          items: state.items,
          filter: state.filter,
        ),
      );
    } on ServerException {
      if (isClosed) return;
      final rolledBack = [
        for (final item in state.items)
          if (item.id == target.id)
            item.copyWith(isRead: target.isRead)
          else
            item,
      ];
      emit(NotificationsError(items: rolledBack, filter: state.filter));
    } finally {
      _updatingIds.remove(target.id);
    }
  }

  Future<void> markAllAsRead() async {
    if (_markingAll || state.unreadCount == 0) return;
    _markingAll = true;
    final previous = state.items;
    final unreadItems = previous.where((item) => !item.isRead).toList();
    final allRead = [for (final item in previous) item.copyWith(isRead: true)];
    emit(NotificationsLoaded(items: allRead, filter: state.filter));
    try {
      if (_repo.hasApi) {
        for (final item in unreadItems) {
          await _repo.setReadStatus(item.id, isRead: true);
        }
      } else {
        await _repo.markAllAsRead();
      }
    } on ServerException {
      if (isClosed) return;
      emit(NotificationsError(items: previous, filter: state.filter));
    } finally {
      _markingAll = false;
    }
  }
}
