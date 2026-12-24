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
import 'package:eba_client/features/main_screen/widget/inspection_project_card.dart';
import 'package:eba_client/features/main_screen/widget/portfolio_header.dart';
import 'package:eba_client/features/main_screen/widget/project_stage_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements BaseApiConsumer {
  _FakeApi(this.response);
  dynamic response;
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
  });
}
