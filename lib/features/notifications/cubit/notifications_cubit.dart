import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../main_screen/data/main_repo.dart';
import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/client_notification.dart';
import '../data/notifications_repo.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo, [this._projects])
    : super(const NotificationsInitial());

  final NotificationsRepo _repo;
  final MainRepo? _projects;
  int _generation = 0;
  int _navigationGeneration = 0;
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

  Future<void> openNotification(
    ClientNotification target, {
    Portfolio? portfolio,
    String? language,
  }) async {
    if (_updatingIds.contains(target.id)) return;
    final navigation = ++_navigationGeneration;
    if (target.isRead) {
      await _navigate(target, portfolio, language, navigation);
      return;
    }
    _updatingIds.add(target.id);
    final readTarget = target.copyWith(isRead: true);
    final updated = [
      for (final item in state.items)
        if (item.id == target.id) readTarget else item,
    ];
    emit(NotificationsLoaded(items: updated, filter: state.filter));
    try {
      await _repo.setReadStatus(target.id, isRead: true);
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
      return;
    } finally {
      _updatingIds.remove(target.id);
    }
    await _navigate(readTarget, portfolio, language, navigation);
  }

  Future<void> _navigate(
    ClientNotification notification,
    Portfolio? portfolio,
    String? language,
    int navigation,
  ) async {
    if (isClosed || navigation != _navigationGeneration) return;

    final reference = notification.projectId;
    final repo = _projects;
    InspectionProject? project;
    if (reference != null) {
      project = portfolio?.projectByReference(reference);
      if (project == null &&
          language != null &&
          repo != null &&
          repo.supportsServerSearch) {
        try {
          project = await repo.findProject(
            language,
            reference,
            isCurrent: () => !isClosed && navigation == _navigationGeneration,
          );
        } on ServerException {
          // Keep the read status and let the screen show the unavailable target.
        }
      }
    }
    if (isClosed || navigation != _navigationGeneration) return;

    emit(
      NotificationNavigate(
        notification: notification,
        project: project,
        items: state.items,
        filter: state.filter,
      ),
    );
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
