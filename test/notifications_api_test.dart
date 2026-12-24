import 'package:dio/dio.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/notifications/cubit/notifications_cubit.dart';
import 'package:eba_client/features/notifications/cubit/notifications_state.dart';
import 'package:eba_client/features/notifications/data/model/client_notification.dart';
import 'package:eba_client/features/notifications/data/notifications_repo.dart';
import 'package:eba_client/features/project/cubit/project_state.dart';
import 'package:eba_client/injector.dart' as injector;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements BaseApiConsumer {
  final Map<String, dynamic> getResponses = {};
  final List<(String, Map<String, dynamic>?, bool)> postCalls = [];
  dynamic Function(String path, Map<String, dynamic>? body, bool form)? onPost;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return getResponses[path];
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    postCalls.add((path, body, formDataIsEnabled));
    if (onPost != null) return onPost!(path, body, formDataIsEnabled);
    return {'success': true, 'code': 200};
  }

  @override
  Future<dynamic> put(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();

  @override
  Future<dynamic> delete(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('NotificationsRepo live APIs', () {
    test(
      'parses empty and populated GET notifications/list responses',
      () async {
        final api = _FakeApi()
          ..getResponses[EndPoints.notifications.url] = {
            'message': 'تم استرجاع الإشعارات بنجاح.',
            'data': [],
            'success': true,
            'code': 200,
          };
        final repo = NotificationsRepo(api: api);

        expect(await repo.getNotifications('ar'), isEmpty);

        api.getResponses[EndPoints.notifications.url] = {
          'message': 'تم استرجاع الإشعارات بنجاح.',
          'data': [
            {
              'id': 1,
              'title_ar': 'تقرير الفحص جاهز',
              'title_en': 'Inspection report ready',
              'body_ar': 'يمكنك استعراض الملاحظات الآن',
              'body_en': 'You can review observations now',
              'type': 'inspection_report',
              'is_read': 0,
              'project_uuid': 'e3ab9ebe-3b12-4f26-9204-1550ac617464',
              'project_name': 'فيلا الشفاء',
              'created_at': '2026-12-24 14:30:00',
            },
            {
              'id': 2,
              'title': 'تأكيد الموعد',
              'body': 'تمت جدولة زيارة الفحص',
              'type': 'visit_scheduled',
              'is_read': 1,
              'created_at': 'منذ ساعتين',
            },
          ],
          'success': true,
          'code': 200,
        };

        final items = await repo.getNotifications('ar');
        expect(items, hasLength(2));
        expect(items.first.id, '1');
        expect(items.first.title, 'تقرير الفحص جاهز');
        expect(items.first.body, 'يمكنك استعراض الملاحظات الآن');
        expect(items.first.type, NotificationType.inspectionReportReady);
        expect(items.first.targetTab, ProjectTab.notes);
        expect(items.first.isRead, isFalse);
        expect(items.first.projectId, 'e3ab9ebe-3b12-4f26-9204-1550ac617464');
        expect(items.last.isRead, isTrue);
        expect(items.last.createdAtLabel, 'منذ ساعتين');

        final itemsEn = await repo.getNotifications('en');
        expect(itemsEn.first.title, 'Inspection report ready');
      },
    );

    test(
      'parses GET notifications/un-read across numeric, map, and list shapes',
      () async {
        final api = _FakeApi();
        final repo = NotificationsRepo(api: api);

        api.getResponses[EndPoints.unreadNotificationsCount.url] = {
          'data': 5,
          'success': true,
          'code': 200,
        };
        expect(await repo.getUnreadCount('ar'), 5);

        api.getResponses[EndPoints.unreadNotificationsCount.url] = {
          'data': {'unread_count': 3},
          'success': true,
          'code': 200,
        };
        expect(await repo.getUnreadCount('ar'), 3);

        api.getResponses[EndPoints.unreadNotificationsCount.url] = {
          'data': [
            {'id': 1},
            {'id': 2},
          ],
          'success': true,
          'code': 200,
        };
        expect(await repo.getUnreadCount('ar'), 2);
      },
    );

    test(
      'POST notification/update-is-read sends multipart notification_id and is_read',
      () async {
        final api = _FakeApi();
        final repo = NotificationsRepo(api: api);

        await repo.setReadStatus('1', isRead: true);
        expect(api.postCalls.last.$1, EndPoints.setNotificationRead.url);
        expect(api.postCalls.last.$2, {'notification_id': 1, 'is_read': 1});
        expect(api.postCalls.last.$3, isTrue);

        await repo.setReadStatus('1', isRead: false);
        expect(api.postCalls.last.$2, {'notification_id': 1, 'is_read': 0});

        api.onPost = (_, _, _) => {'success': false, 'message': 'Invalid id'};
        expect(
          () => repo.setReadStatus('1', isRead: true),
          throwsA(isA<FetchDataException>()),
        );
      },
    );

    test(
      'NotificationsCubit markAllAsRead updates each unread item via API and rolls back on error',
      () async {
        final api = _FakeApi()
          ..getResponses[EndPoints.notifications.url] = {
            'data': [
              {
                'id': 10,
                'title': 'إشعار 1',
                'body': 'نص 1',
                'is_read': 0,
                'created_at': '2026-12-24 10:00:00',
              },
              {
                'id': 11,
                'title': 'إشعار 2',
                'body': 'نص 2',
                'is_read': 0,
                'created_at': '2026-12-24 11:00:00',
              },
            ],
            'success': true,
            'code': 200,
          };
        final cubit = NotificationsCubit(NotificationsRepo(api: api));
        addTearDown(cubit.close);

        await cubit.load('ar');
        expect(cubit.state.unreadCount, 2);

        await cubit.markAllAsRead();
        expect(cubit.state.unreadCount, 0);
        expect(api.postCalls.map((c) => c.$2?['notification_id']), [10, 11]);

        // Error rolls back optimistic toggle.
        api.onPost = (_, _, _) => throw const FetchDataException();
        await cubit.toggleRead(cubit.state.items.first);
        expect(cubit.state, isA<NotificationsError>());
        expect(cubit.state.items.first.isRead, isTrue);
      },
    );

    test('DI wires BaseApiConsumer into NotificationsRepo', () async {
      addTearDown(() async => injector.serviceLocator.reset());
      await injector.setupDependencies();
      injector.registerRepositories();

      final repo = injector.serviceLocator<NotificationsRepo>();
      expect(repo.hasApi, isTrue);
    });
  });
}
