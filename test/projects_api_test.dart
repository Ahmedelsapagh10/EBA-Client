import 'dart:async';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/login/data/model/login_model.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/main_screen/screens/main_screen.dart';
import 'package:eba_client/features/main_screen/widget/add_project_card.dart';
import 'package:eba_client/features/main_screen/widget/inspection_project_card.dart';
import 'package:eba_client/features/main_screen/widget/portfolio_header.dart';
import 'package:eba_client/features/main_screen/widget/project_stage_filter.dart';
import 'package:eba_client/features/notifications/cubit/notifications_cubit.dart';
import 'package:eba_client/features/notifications/cubit/notifications_state.dart';
import 'package:eba_client/features/notifications/data/model/client_notification.dart';
import 'package:eba_client/features/notifications/data/notifications_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements BaseApiConsumer {
  _FakeApi(this.response);
  dynamic response;
  FutureOr<dynamic> Function(Map<String, dynamic>?)? onGet;
  String? lastGetPath;
  Map<String, dynamic>? lastQueryParameters;
  final List<(String, Map<String, dynamic>?)> recordedGets = [];

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    lastGetPath = path;
    lastQueryParameters = queryParameters;
    recordedGets.add((path, queryParameters));
    if (onGet case final handler?) return handler(queryParameters);
    return response;
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();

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

class _FakeSessionLogin extends LoginRepo {
  _FakeSessionLogin(this._session);
  final LoginModel? _session;

  @override
  LoginModel? get session => _session;
}

Map<String, dynamic> _sampleResponse() => {
  'data': {
    'stats': {
      'projects_count': 4,
      'total_reports_approved_count': 2,
      'total_tickets_count': 6,
      'total_visits_count': 2,
    },
    'projects': [
      {
        'id': 2,
        'uuid': '38020075-9e87-410d-954f-e00fa44cem99',
        'building_image': null,
        'project_name': 'فيلا سكنية ',
        'package_name': 'الأساسية',
        'address': 'العليا , القصيم',
        'district_name': 'العليا',
        'tickets_count': 0,
        'report_project_revision': {
          'revision': 'V0',
          'technical_manager_approved_date': null,
        },
        'confirmation_project_revision': null,
        'current_project_step': {
          'key': 'inspection_visit',
          'title': 'زيارة الفحص',
          'order': 2,
          'status': 'pending',
          'status_label': 'قيد الانتظار',
        },
        'project_steps': [
          {
            'key': 'inspection_request',
            'title': 'طلب الفحص',
            'order': 1,
            'status': 'completed',
            'status_label': 'مكتمل',
          },
          {
            'key': 'inspection_visit',
            'title': 'زيارة الفحص',
            'order': 2,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'inspection_report',
            'title': 'تقرير الفحص',
            'order': 3,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'closed',
            'title': 'إغلاق',
            'order': 4,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
        ],
      },
      {
        'id': 9,
        'uuid': '38020075-9e87-410d-954f-e00fa44cec57',
        'building_image': null,
        'project_name': null,
        'package_name': null,
        'address': 'المرقب , القصيم',
        'district_name': 'المرقب',
        'tickets_count': 0,
        'report_project_revision': {
          'revision': 'V0',
          'technical_manager_approved_date': null,
        },
        'confirmation_project_revision': null,
        'current_project_step': {
          'key': 'inspection_visit',
          'title': 'زيارة الفحص',
          'order': 2,
          'status': 'pending',
          'status_label': 'قيد الانتظار',
        },
        'project_steps': [
          {
            'key': 'inspection_request',
            'title': 'طلب الفحص',
            'order': 1,
            'status': 'completed',
            'status_label': 'مكتمل',
          },
          {
            'key': 'inspection_visit',
            'title': 'زيارة الفحص',
            'order': 2,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'inspection_report',
            'title': 'تقرير الفحص',
            'order': 3,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'closed',
            'title': 'إغلاق',
            'order': 4,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
        ],
      },
      {
        'id': 14,
        'uuid': '0f30a6b6-846c-4e59-ba9f-97cb1eaaeccf',
        'building_image': null,
        'project_name': null,
        'package_name': null,
        'address': 'رامات , القصيم',
        'district_name': 'رامات',
        'tickets_count': 0,
        'report_project_revision': {
          'revision': 'V0',
          'technical_manager_approved_date': null,
        },
        'confirmation_project_revision': null,
        'current_project_step': {
          'key': 'inspection_visit',
          'title': 'زيارة الفحص',
          'order': 2,
          'status': 'pending',
          'status_label': 'قيد الانتظار',
        },
        'project_steps': [
          {
            'key': 'inspection_request',
            'title': 'طلب الفحص',
            'order': 1,
            'status': 'completed',
            'status_label': 'مكتمل',
          },
          {
            'key': 'inspection_visit',
            'title': 'زيارة الفحص',
            'order': 2,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'inspection_report',
            'title': 'تقرير الفحص',
            'order': 3,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'closed',
            'title': 'إغلاق',
            'order': 4,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
        ],
      },
      {
        'id': 19,
        'uuid': '64c3f531-555b-4ed7-9856-4b2178e5885d',
        'building_image':
            'https://cpv-new.ams3.digitaloceanspaces.com/eba/uploads/inspection/1798011135272360_camera.webp',
        'project_name': 'Test Project by Mustafa Samy',
        'package_name': 'المتقدمة',
        'address':
            'الروضة , القصيم - مبنى تجاري - مبنى من طابق واحد يحتوي 2 مساحة',
        'district_name': 'الروضة',
        'tickets_count': 6,
        'report_project_revision': {
          'revision': 'V0',
          'technical_manager_approved_date': '15 ديسمبر 2026',
        },
        'confirmation_project_revision': {
          'revision': 'V00',
          'technical_manager_approved_date': null,
        },
        'current_project_step': {
          'key': 'confirmation_visit',
          'title': 'الزيارة التأكيدية',
          'order': 4,
          'status': 'in_progress',
          'status_label': 'قيد التنفيذ',
        },
        'project_steps': [
          {
            'key': 'inspection_request',
            'title': 'طلب الفحص',
            'order': 1,
            'status': 'completed',
            'status_label': 'مكتمل',
          },
          {
            'key': 'inspection_visit',
            'title': 'زيارة الفحص',
            'order': 2,
            'status': 'completed',
            'status_label': 'مكتمل',
          },
          {
            'key': 'inspection_report',
            'title': 'تقرير الفحص',
            'order': 3,
            'status': 'completed',
            'status_label': 'مكتمل',
          },
          {
            'key': 'confirmation_visit',
            'title': 'الزيارة التأكيدية',
            'order': 4,
            'status': 'in_progress',
            'status_label': 'قيد التنفيذ',
          },
          {
            'key': 'confirmation_report',
            'title': 'تقرير الزيارة التأكيدية',
            'order': 5,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
          {
            'key': 'closed',
            'title': 'إغلاق',
            'order': 6,
            'status': 'pending',
            'status_label': 'قيد الانتظار',
          },
        ],
      },
    ],
  },
  'success': true,
  'code': 200,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('MainRepo.getProjects', () {
    test(
      'parses stats, nullable fields, revisions, and dynamic steps',
      () async {
        final api = _FakeApi(_sampleResponse());
        final login = _FakeSessionLogin(
          const LoginModel(
            token: 'secret',
            name: 'eba EndUser',
            mobile: '0550000000',
          ),
        );
        final repo = MainRepo(api: api, login: login);

        final portfolio = await repo.getProjects('ar');

        expect(api.lastGetPath, EndPoints.projectsUrl);
        expect(portfolio.name, 'eba EndUser');
        expect(portfolio.phone, '0550000000');
        expect(portfolio.projectCount, 4);
        expect(portfolio.reportCount, 2);
        expect(portfolio.observationCount, 6);
        expect(portfolio.visitsCount, 2);
        expect(portfolio.projects, hasLength(4));

        // Project #2: trimmed name, unapproved V0 revision ignored, 4 steps.
        final p2 = portfolio.projects[0];
        expect(p2.id, '#2');
        expect(p2.apiUuid, '38020075-9e87-410d-954f-e00fa44cem99');
        expect(p2.name, 'فيلا سكنية');
        expect(p2.package, 'الأساسية');
        expect(p2.inspectionReport, isNull);
        expect(p2.confirmationReport, isNull);
        expect(p2.steps, hasLength(4));
        expect(p2.status, InspectionStatus.requested);

        // Project #9: nullable name/package/image fallback cleanly.
        final p9 = portfolio.projects[1];
        expect(p9.id, '#9');
        expect(p9.name, 'مشروع #9');
        expect(p9.package, isEmpty);
        expect(p9.image, isNull);
        expect(p9.districtName, 'المرقب');

        // Project #19: approved V0 dateLabel, unapproved V00 ignored, 6 steps.
        final p19 = portfolio.projects[3];
        expect(p19.id, '#19');
        expect(p19.apiUuid, '64c3f531-555b-4ed7-9856-4b2178e5885d');
        expect(p19.observationCount, 6);
        expect(p19.inspectionReport?.version, 'V0');
        expect(p19.inspectionReport?.date, isNull);
        expect(p19.inspectionReport?.dateLabel, '15 ديسمبر 2026');
        expect(p19.confirmationReport, isNull);
        expect(p19.steps, hasLength(6));
        expect(p19.currentStep?.isInProgress, isTrue);
        expect(p19.status, InspectionStatus.confirmationScheduled);
      },
    );

    test('handles empty project list and zero stats', () async {
      final api = _FakeApi({
        'data': {
          'stats': {
            'projects_count': 0,
            'total_reports_approved_count': 0,
            'total_tickets_count': 0,
            'total_visits_count': 0,
          },
          'projects': [],
        },
        'success': true,
        'code': 200,
      });
      final repo = MainRepo(api: api);
      final portfolio = await repo.getProjects('ar');

      expect(portfolio.projects, isEmpty);
      expect(portfolio.projectCount, 0);
      expect(portfolio.reportCount, 0);
      expect(portfolio.observationCount, 0);
      expect(portfolio.visitsCount, 0);
      expect(api.lastQueryParameters, isNull);
    });

    test(
      'forwards non-empty search query param and omits blank search',
      () async {
        final api = _FakeApi(_sampleResponse());
        final repo = MainRepo(api: api);

        await repo.getProjects('ar', search: '  الروضة  ');
        expect(api.lastGetPath, EndPoints.projectsUrl);
        expect(api.lastQueryParameters, {'search': 'الروضة'});

        await repo.getProjects('ar', search: '   ');
        expect(api.lastQueryParameters, isNull);
      },
    );

    test(
      'throws on success:false, malformed payload, or missing API',
      () async {
        expect(
          () => MainRepo().getProjects('ar'),
          throwsA(isA<ServerException>()),
        );
        expect(
          () => MainRepo(
            api: _FakeApi({'success': false, 'message': 'Denied'}),
          ).getProjects('ar'),
          throwsA(isA<FetchDataException>()),
        );
        expect(
          () => MainRepo(
            api: _FakeApi({'success': true, 'data': {}}),
          ).getProjects('ar'),
          throwsA(isA<FetchDataException>()),
        );
      },
    );
  });

  group('Project pagination', () {
    Map<String, dynamic> page(int current, int last, List<int> ids) => {
      'data': {
        'stats': {
          'projects_count': 24,
          'total_reports_approved_count': 5,
          'total_tickets_count': 6,
          'total_visits_count': 2,
        },
        'projects': {
          'data': [
            for (final id in ids)
              {'id': id, 'uuid': 'project-$id', 'project_name': 'Project $id'},
          ],
          'links': {'next': current == last ? null : '?page=${current + 1}'},
          'meta': {'current_page': current, 'last_page': last, 'total': 6},
        },
      },
      'success': true,
      'code': 200,
    };

    test('reads nested projects and sends search with the next page', () async {
      final api = _FakeApi(null)
        ..onGet = (query) =>
            query?['page'] == 2 ? page(2, 2, [5, 6]) : page(1, 2, [1, 2, 3, 4]);
      final repo = MainRepo(api: api);

      final first = await repo.getProjects('en', search: ' Project ');
      final next = await repo.getProjectsPage(
        'en',
        search: ' Project ',
        page: first.nextPage!,
      );
      expect(first.projectCount, 24);
      expect(first.resultCount, 6);
      expect(first.projects.map((p) => p.id), ['#1', '#2', '#3', '#4']);
      expect(next.projects.map((p) => p.id), ['#5', '#6']);
      expect(next.nextPage, isNull);
      expect(api.recordedGets.map((call) => call.$2), [
        {'search': 'Project'},
        {'search': 'Project', 'page': 2},
      ]);

      api.onGet = (_) => page(1, 2, [1]);
      await expectLater(
        repo.getProjectsPage('en', page: 2),
        throwsA(isA<FetchDataException>()),
      );
    });

    test('discards old pages during search debounce and refresh', () async {
      final staleSearchPage = Completer<Object>();
      final staleRefreshPage = Completer<Object>();
      final api = _FakeApi(null)
        ..onGet = (query) {
          if (query?['page'] == 2) {
            return query?['search'] == null
                ? staleSearchPage.future
                : staleRefreshPage.future;
          }
          return query?['search'] == 'new' ? page(1, 2, [3]) : page(1, 2, [1]);
        };
      final cubit = MainCubit(MainRepo(api: api), LoginRepo());
      addTearDown(cubit.close);
      await cubit.load('en');

      final searching = cubit.loadMore('en');
      await cubit.loadMore('en');
      expect(api.recordedGets, hasLength(2));
      cubit.search('en', 'new');
      staleSearchPage.complete(page(2, 2, [2]));
      await searching;
      expect(cubit.state.portfolio!.projects.map((p) => p.id), ['#1']);

      cubit.search('en', 'new', immediate: true);
      await cubit.stream.firstWhere((state) => state is MainLoaded);
      expect(cubit.state.visible.map((p) => p.id), ['#3']);
      final refreshing = cubit.loadMore('en');
      await cubit.load('en');
      staleRefreshPage.complete(page(2, 2, [4]));
      await refreshing;
      expect(cubit.state.portfolio!.projects.map((p) => p.id), ['#3']);
      expect(api.recordedGets.last.$2, {'search': 'new'});
    });

    test('resolves a notification target on a later project page', () async {
      final api = _FakeApi(null)
        ..onGet = (query) =>
            query?['page'] == 2 ? page(2, 3, [5, 6]) : page(1, 3, [1, 2, 3, 4]);
      final repo = MainRepo(api: api);
      final first = await repo.getProjects('en');
      api.recordedGets.clear();
      final cubit = NotificationsCubit(NotificationsRepo(), repo);
      addTearDown(cubit.close);
      await cubit.openNotification(
        ClientNotification(
          id: 'notification-1',
          type: NotificationType.general,
          title: 'Project update',
          body: '',
          createdAt: DateTime(2026),
          isRead: true,
          projectId: 'project-5',
        ),
        portfolio: first,
        language: 'en',
      );
      expect((cubit.state as NotificationNavigate).project?.id, '#5');
      expect(api.recordedGets.map((call) => call.$2), [
        null,
        {'page': 2},
      ]);
    });

    testWidgets('loads on scroll, retries, and appends unique projects', (
      tester,
    ) async {
      final api = _FakeApi(null);
      var attempts = 0;
      api.onGet = (query) {
        if (query?['page'] != 2) return page(1, 2, [1, 2, 3, 4]);
        if (++attempts == 1) throw const FetchDataException();
        return page(2, 2, [4, 5, 6]);
      };
      final cubit = MainCubit(MainRepo(api: api), LoginRepo());
      addTearDown(cubit.close);
      rootBundle.evict('assets/lang/en.json');
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: const Locale('en'),
          saveLocale: false,
          child: Builder(
            builder: (context) => MaterialApp(
              theme: AppTheme.lightTheme,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: BlocProvider.value(value: cubit, child: const MainScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(attempts, 0);
      expect(
        tester.widget<AddProjectCard>(find.byType(AddProjectCard)).projectCount,
        6,
      );
      final scroll = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );
      scroll.controller!.jumpTo(scroll.controller!.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(attempts, 1);
      expect(cubit.state.visible, hasLength(4));
      scroll.controller!.jumpTo(scroll.controller!.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Retry'));
      await tester.pumpAndSettle();

      expect(cubit.state.visible.map((p) => p.id), [
        '#1',
        '#2',
        '#3',
        '#4',
        '#5',
        '#6',
      ]);
      expect(cubit.state.portfolio!.projectCount, 24);
      expect(cubit.state.portfolio!.nextPage, isNull);
      scroll.controller!.jumpTo(scroll.controller!.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Project 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  test(
    'MainCubit searches by id, name, and district while keeping stats',
    () async {
      final repo = MainRepo(
        api: _FakeApi(_sampleResponse()),
        login: _FakeSessionLogin(
          const LoginModel(token: 'secret', name: 'eba EndUser'),
        ),
      );
      final cubit = MainCubit(repo, LoginRepo());
      addTearDown(cubit.close);

      await cubit.load('ar');
      cubit.filter('#19', null);
      expect(cubit.state.visible.map((p) => p.id), ['#19']);
      expect(cubit.state.portfolio!.projectCount, 4);
      expect(cubit.state.portfolio!.visitsCount, 2);

      cubit.filter('المرقب', null);
      expect(cubit.state.visible.map((p) => p.id), ['#9']);

      cubit.filter('Mustafa', null);
      expect(cubit.state.visible.map((p) => p.id), ['#19']);
    },
  );

  test(
    'MainCubit.search debounces requests, keeps server-matched items, and cancels on close',
    () async {
      final api = _FakeApi(_sampleResponse());
      final repo = MainRepo(
        api: api,
        login: _FakeSessionLogin(
          const LoginModel(token: 'secret', name: 'eba EndUser'),
        ),
      );
      final cubit = MainCubit(
        repo,
        LoginRepo(),
        null,
        const Duration(milliseconds: 60),
      );
      addTearDown(cubit.close);

      await cubit.load('ar');
      expect(api.recordedGets, hasLength(1));

      // Rapid typing should debounce into a single API call with the final term.
      cubit.search('ar', '055');
      cubit.search('ar', '055123');
      cubit.search('ar', '0551234567');
      expect(cubit.state.query, '0551234567');
      expect(api.recordedGets, hasLength(1));

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(api.recordedGets, hasLength(2));
      expect(api.recordedGets.last.$2, {'search': '0551234567'});
      // Server-filtered items remain visible even if the term isn't in local card fields.
      expect(cubit.state.serverFiltered, isTrue);
      expect(cubit.state.visible, hasLength(4));

      // Status filter still narrows server-returned results.
      cubit.filter(cubit.state.query, InspectionStatus.confirmationScheduled);
      expect(cubit.state.visible.map((p) => p.id), ['#19']);

      // Immediate clear cancels debounce and fetches unfiltered list right away.
      cubit.search('ar', '', immediate: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(api.recordedGets, hasLength(3));
      expect(api.recordedGets.last.$2, isNull);

      // Pending debounce timer is cancelled when cubit closes.
      cubit.search('ar', 'after-close');
      await cubit.close();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(api.recordedGets, hasLength(3));
    },
  );

  test(
    'MainCubit filters by ProjectStageKey and ProjectStepStatus independently and combined',
    () async {
      final repo = MainRepo(
        api: _FakeApi(_sampleResponse()),
        login: _FakeSessionLogin(
          const LoginModel(token: 'secret', name: 'eba EndUser'),
        ),
      );
      final cubit = MainCubit(repo, LoginRepo());
      addTearDown(cubit.close);

      await cubit.load('ar');
      expect(cubit.state.visible, hasLength(4));

      // 3 projects are in inspection_visit (pending), 1 in confirmation_visit (in_progress).
      cubit.selectStage(ProjectStageKey.inspectionVisit);
      expect(cubit.state.visible.map((p) => p.id), ['#2', '#9', '#14']);

      cubit.selectStepStatus(ProjectStepStatus.inProgress);
      expect(cubit.state.visible, isEmpty);

      cubit.selectStage(ProjectStageKey.confirmationVisit);
      expect(cubit.state.visible.map((p) => p.id), ['#19']);

      // Clearing stage keeps stepStatus filter active.
      cubit.selectStage(null);
      expect(cubit.state.visible.map((p) => p.id), ['#19']);

      cubit.selectStepStatus(ProjectStepStatus.pending);
      expect(cubit.state.visible.map((p) => p.id), ['#2', '#9', '#14']);

      // Reset load clears both filters.
      await cubit.load('ar', reset: true);
      expect(cubit.state.stageKey, isNull);
      expect(cubit.state.stepStatus, isNull);
      expect(cubit.state.visible, hasLength(4));
    },
  );

  testWidgets(
    'ProjectStageFilter displays 6 stages and 3 colored status pills',
    (tester) async {
      final repo = MainRepo(
        api: _FakeApi(_sampleResponse()),
        login: _FakeSessionLogin(
          const LoginModel(token: 'secret', name: 'eba EndUser'),
        ),
      );
      final cubit = MainCubit(repo, LoginRepo());
      addTearDown(cubit.close);
      await cubit.load('ar');

      await tester.pumpWidget(
        EasyLocalization(
          key: const ValueKey('stage-filter-test'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: const Locale('ar'),
          saveLocale: false,
          child: Builder(
            builder: (context) => MaterialApp(
              theme: AppTheme.lightTheme,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: BlocProvider.value(
                value: cubit,
                child: Scaffold(
                  body: BlocBuilder<MainCubit, MainState>(
                    builder: (_, state) => ProjectStageFilter(state: state),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('طلب الفحص'), findsOneWidget);
      expect(find.text('زيارة الفحص'), findsOneWidget);
      expect(find.text('تقرير الفحص'), findsOneWidget);
      expect(find.text('مكتمل'), findsOneWidget);
      expect(find.text('قيد التنفيذ'), findsOneWidget);
      expect(find.text('قيد الانتظار'), findsOneWidget);

      await tester.tap(find.text('قيد التنفيذ'));
      await tester.pumpAndSettle();
      expect(cubit.state.stepStatus, ProjectStepStatus.inProgress);
      expect(cubit.state.visible.map((p) => p.id), ['#19']);

      // Tapping the same status pill toggles it off.
      await tester.tap(find.text('قيد التنفيذ'));
      await tester.pumpAndSettle();
      expect(cubit.state.stepStatus, isNull);
      expect(cubit.state.visible, hasLength(4));
    },
  );

  testWidgets('PortfolioHeader renders 4 stats and cards hide empty fields', (
    tester,
  ) async {
    rootBundle.evict('assets/lang/ar.json');
    final repo = MainRepo(
      api: _FakeApi(_sampleResponse()),
      login: _FakeSessionLogin(
        const LoginModel(token: 'secret', name: 'eba EndUser'),
      ),
    );
    final portfolio = await repo.getProjects('ar');

    await tester.pumpWidget(
      EasyLocalization(
        key: const ValueKey('portfolio-header-test'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('ar'),
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            theme: AppTheme.lightTheme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    PortfolioHeader(
                      portfolio: portfolio,
                      onNotifications: () {},
                      onLogout: () {},
                    ),
                    InspectionProjectCard(
                      project: portfolio.projects[1],
                      onOpen: () {},
                    ),
                    InspectionProjectCard(
                      project: portfolio.projects[3],
                      onOpen: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مشاريع'), findsOneWidget);
    expect(find.text('تقارير'), findsOneWidget);
    expect(find.text('ملاحظة'), findsOneWidget);
    expect(find.text('زيارات'), findsOneWidget);
    expect(find.text('مشروع #9'), findsOneWidget);
    expect(find.text('المرقب , القصيم'), findsOneWidget);
    expect(find.text('الباقة: '), findsNothing);
    expect(find.text('زيارة الفحص · قيد الانتظار'), findsOneWidget);
    expect(find.text('الزيارة التأكيدية · قيد التنفيذ'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
    expect(find.byIcon(Icons.arrow_forward_ios), findsNothing);
    expect(find.text('باقة المتقدمة'), findsOneWidget);
    expect(find.text('6 ملاحظة'), findsOneWidget);
  });
}
