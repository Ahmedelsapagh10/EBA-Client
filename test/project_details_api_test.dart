import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/project/cubit/notes_cubit.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';
import 'package:eba_client/features/project/presentation/screens/project_screen.dart';
import 'package:eba_client/features/project/presentation/widgets/project_location.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements BaseApiConsumer {
  _FakeApi(this.response);
  dynamic response;
  String? lastPostPath;
  Map<String, dynamic>? lastPostBody;

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    lastPostPath = path;
    lastPostBody = body;
    return response;
  }

  @override
  Future<dynamic> get(
    String path, {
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

Map<String, dynamic> _pendingProjectDetailsResponse() => {
  'project_overview_details': {
    'id': 100,
    'uuid': 'e3ab9ebe-3b12-4f26-9204-1550ac617464',
    'building_image': null,
    'project_name': null,
    'location': {'address': null, 'coordinates': null},
    'package_name': null,
    'building_type_with_floors_and_annexes': null,
    'district_name': 'الشفاء',
    'report_project_revision': {
      'revision': 'V0',
      'technical_manager_approved_date': null,
      'eba_report_url': null,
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
    'client_name': 'eba EndUser',
    'built_up_area': '0.00',
    'occupancy_year': null,
    'inspection_visit_date': null,
    'inspector_name_for_inspection_visit': null,
    'inspector_name_for_confirmation_visit': null,
    'buildings': '',
    'total_floors': null,
    'total_spaces': 0,
  },
  'summary_of_technical_notes': {
    'total_observations': 0,
    'high_severity_count': {
      'high_severity_count': 0,
      'degree_color': '#BC2D20',
    },
    'medium_severity_count': {
      'medium_severity_count': 0,
      'degree_color': '#C08018',
    },
    'low_severity_count': {'low_severity_count': 0, 'degree_color': '#3C7FB5'},
    'rectified_ratio': {'rectified_ratio': 0, 'degree_color': null},
    'partially_rectified_ratio': {
      'partially_rectified_ratio': 0,
      'degree_color': null,
    },
    'not_rectified_ratio': {'not_rectified_ratio': 0, 'degree_color': null},
  },
  'technical_notes_details': {
    'summary_of_floor': [],
    'summary_of_specialization': [],
    'summary_of_degree': [],
    'summary_of_confirmation_visit': [],
  },
};

Map<String, dynamic> _activeProjectDetailsResponse() => {
  'data': {
    'project_overview_details': {
      'id': 19,
      'uuid': '64c3f531-555b-4ed7-9856-4b2178e5885d',
      'building_image': 'https://cdn.example.com/villa.webp',
      'project_name': 'فيلا الروضة',
      'location': {
        'address': 'الروضة , الرياض',
        'coordinates': {'lat': 24.7136, 'lng': 46.6753},
      },
      'package_name': 'المتقدمة',
      'building_type_with_floors_and_annexes': 'فيلا سكنية - طابقين وملحق',
      'district_name': 'الروضة',
      'report_project_revision': {
        'revision': 'V0',
        'technical_manager_approved_date': '15 ديسمبر 2026',
        'eba_report_url': 'https://cdn.example.com/reports/v0.pdf',
      },
      'confirmation_project_revision': {
        'revision': 'V00',
        'technical_manager_approved_date': null,
        'confirmation_report_url': 'https://cdn.example.com/reports/v00.pdf',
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
          'key': 'confirmation_visit',
          'title': 'الزيارة التأكيدية',
          'order': 4,
          'status': 'in_progress',
          'status_label': 'قيد التنفيذ',
        },
      ],
      'client_name': 'أحمد السباغ',
      'built_up_area': '450.00',
      'occupancy_year': '2022',
      'inspection_visit_date': '2026-12-10',
      'inspector_name_for_inspection_visit': 'م. خالد العتيبي',
      'inspector_name_for_confirmation_visit': 'م. عمر الدوسري',
      'buildings': 'Building 1,Building 2,Building 3',
      'total_floors': 3,
      'total_spaces': 12,
    },
    'summary_of_technical_notes': {
      'total_observations': 6,
      'high_severity_count': {
        'high_severity_count': 2,
        'degree_color': '#BC2D20',
      },
      'medium_severity_count': {
        'medium_severity_count': 3,
        'degree_color': '#C08018',
      },
      'low_severity_count': {
        'low_severity_count': 1,
        'degree_color': '#3C7FB5',
      },
      'rectified_ratio': {'rectified_ratio': 50, 'degree_color': '#16A34A'},
      'partially_rectified_ratio': {
        'partially_rectified_ratio': 25,
        'degree_color': null,
      },
      'not_rectified_ratio': {'not_rectified_ratio': 25, 'degree_color': null},
    },
    'technical_notes_details': {
      'summary_of_floor': [
        {
          'building_name': 'Building 1',
          'floor_name': 'Ground Floor',
          'total_observations': 6,
          'spaces': [
            {'space_name': "Women's Majlis 1", 'total_tickets': 3},
            {'space_name': "Men's Majlis 1", 'total_tickets': 3},
          ],
        },
      ],
      'summary_of_specialization': [
        {
          'specialization_name': 'الملاحظات الإنشائية',
          'total_tickets': 1,
          'total_report_type_tickets': 1,
          'degrees': [
            {
              'degree_name': 'متوسط',
              'degree_color': '#C08018',
              'total_tickets': 1,
              'percentage': 100,
            },
          ],
          'total_confirmation_type_tickets': 1,
          'confirmation_degrees': [
            {
              'degree_name': 'تمت المعالجة',
              'degree_color': null,
              'total_tickets': 1,
              'percentage': 100,
            },
          ],
        },
      ],
      'summary_of_degree': [
        {'degree_name': 'متوسط', 'total_tickets': 4},
        {'degree_name': 'طفيف', 'total_tickets': 2},
      ],
      'summary_of_confirmation_visit': [
        {'confirmation_degree_name': 'تمت المعالجة', 'total_tickets': 1},
        {'confirmation_degree_name': 'لم تُعالَج', 'total_tickets': 1},
      ],
    },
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

  group('MainRepo.getInspection (POST project/details)', () {
    test(
      'posts project_uuid and parses nullable pending project details',
      () async {
        final api = _FakeApi(_pendingProjectDetailsResponse());
        final repo = MainRepo(api: api);

        final inspection = await repo.getInspection(
          'e3ab9ebe-3b12-4f26-9204-1550ac617464',
          'ar',
        );

        expect(api.lastPostPath, EndPoints.inspection.url);
        expect(api.lastPostBody, {
          'project_uuid': 'e3ab9ebe-3b12-4f26-9204-1550ac617464',
        });

        final project = inspection.project!;
        expect(project.id, '#100');
        expect(project.apiUuid, 'e3ab9ebe-3b12-4f26-9204-1550ac617464');
        expect(project.name, 'مشروع #100');
        expect(project.districtName, 'الشفاء');
        expect(project.address, 'الشفاء');
        expect(project.clientName, 'eba EndUser');
        expect(project.area, isNull); // "0.00" treated as absent
        expect(project.totalSpaces, 0);
        expect(project.inspectionReport, isNull); // unapproved V0 with null url
        expect(project.steps, hasLength(4));
        expect(project.currentStageKey, ProjectStageKey.inspectionVisit);
        expect(project.currentStepStatus, ProjectStepStatus.pending);

        expect(inspection.totalNotesCount, 0);
        expect(inspection.summary?.high.color, const Color(0xFFBC2D20));
        expect(inspection.summary?.medium.color, const Color(0xFFC08018));
        expect(inspection.summary?.low.color, const Color(0xFF3C7FB5));
        expect(inspection.technicalDetails?.isEmpty, isTrue);
      },
    );

    test(
      'parses wrapped data response with report URL, coordinates, and note summaries',
      () async {
        final api = _FakeApi(_activeProjectDetailsResponse());
        final repo = MainRepo(api: api);

        final inspection = await repo.getInspection(
          '64c3f531-555b-4ed7-9856-4b2178e5885d',
          'ar',
        );

        final project = inspection.project!;
        expect(project.name, 'فيلا الروضة');
        expect(project.package, 'المتقدمة');
        expect(project.propertyType, 'فيلا سكنية - طابقين وملحق');
        expect(project.area, '450 m²');
        expect(project.age, '2022');
        expect(project.coordinates, '24.7136, 46.6753');
        expect(project.inspector, 'م. خالد العتيبي');
        expect(project.confirmationInspector, 'م. عمر الدوسري');
        expect(project.buildings, 'Building 1، Building 2، Building 3');
        expect(project.totalFloors, 3);
        expect(project.totalSpaces, 12);
        expect(
          project.inspectionReport?.reportUrl,
          'https://cdn.example.com/reports/v0.pdf',
        );
        expect(
          project.confirmationReport?.reportUrl,
          'https://cdn.example.com/reports/v00.pdf',
        );

        expect(inspection.totalNotesCount, 6);
        expect(inspection.severityCount(Severity.high), 2);
        expect(inspection.severityCount(Severity.mid), 3);
        expect(inspection.severityCount(Severity.low), 1);
        expect(inspection.repairRate, 50);

        final details = inspection.technicalDetails!;
        expect(
          details.summaryOfFloor.single.displayTitle,
          'Building 1 · Ground Floor',
        );
        expect(details.summaryOfFloor.single.totalObservations, 6);
        expect(details.summaryOfFloor.single.spaces, hasLength(2));
        expect(
          details.summaryOfSpecialization.single.specializationName,
          'الملاحظات الإنشائية',
        );
        expect(
          details.summaryOfSpecialization.single.degrees.single.percentage,
          100,
        );
        expect(
          details
              .summaryOfSpecialization
              .single
              .confirmationDegrees
              .single
              .degreeName,
          'تمت المعالجة',
        );
        expect(details.summaryOfDegree, hasLength(2));
        expect(details.summaryOfConfirmationVisit.first.label, 'تمت المعالجة');
        expect(details.summaryOfConfirmationVisit.first.totalTickets, 1);
      },
    );

    test('throws on missing api, success:false, or invalid payload', () async {
      expect(
        () => MainRepo().getInspection('uuid', 'ar'),
        throwsA(isA<ServerException>()),
      );
      expect(
        () => MainRepo(
          api: _FakeApi({'success': false, 'message': 'Not found'}),
        ).getInspection('uuid', 'ar'),
        throwsA(isA<FetchDataException>()),
      );
      expect(
        () => MainRepo(api: _FakeApi({'data': {}})).getInspection('uuid', 'ar'),
        throwsA(isA<FetchDataException>()),
      );
    });
  });

  testWidgets('ProjectScreen displays live project/details overview fields', (
    tester,
  ) async {
    rootBundle.evict('assets/lang/ar.json');
    final api = _FakeApi(_pendingProjectDetailsResponse());
    final repo = MainRepo(api: api);
    const seedProject = InspectionProject(
      id: '#100',
      uuid: 'e3ab9ebe-3b12-4f26-9204-1550ac617464',
      name: 'مشروع #100',
      location: 'الشفاء',
      propertyType: '',
      package: '',
      status: InspectionStatus.requested,
    );

    await tester.pumpWidget(
      EasyLocalization(
        key: const ValueKey('project-details-screen-test'),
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
            home: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => ProjectCubit(repo, seedProject)..load('ar'),
                ),
                BlocProvider(create: (_) => NotesCubit()),
              ],
              child: const ProjectScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مشروع #100'), findsWidgets);
    expect(find.text('الشفاء'), findsWidgets);
    expect(find.text('زيارة الفحص · قيد الانتظار'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('eba EndUser'), findsOneWidget);
  });

  testWidgets(
    'ProjectScreen renders rectification ratios, specializations, and floor spaces',
    (tester) async {
      rootBundle.evict('assets/lang/ar.json');
      final api = _FakeApi(_activeProjectDetailsResponse());
      final repo = MainRepo(api: api);
      const seedProject = InspectionProject(
        id: '#19',
        uuid: '64c3f531-555b-4ed7-9856-4b2178e5885d',
        name: 'فيلا الروضة',
        location: 'الروضة',
        propertyType: '',
        package: '',
        status: InspectionStatus.confirmationScheduled,
      );

      await tester.pumpWidget(
        EasyLocalization(
          key: const ValueKey('project-breakdown-screen-test'),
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
              home: MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => ProjectCubit(repo, seedProject)..load('ar'),
                  ),
                  BlocProvider(create: (_) => NotesCubit()),
                ],
                child: const ProjectScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('نسب المعالجة التأكيدية'), findsOneWidget);
      expect(find.text('التوزيع حسب التخصص'), findsOneWidget);
      expect(find.text('الملاحظات الإنشائية'), findsOneWidget);
      expect(find.text('التوزيع حسب الأدوار والفراغات'), findsOneWidget);
      expect(find.text('Building 1 · Ground Floor'), findsOneWidget);
      expect(find.text("Women's Majlis 1 (3)"), findsOneWidget);
    },
  );

  group('ProjectLocation (OpenStreetMap)', () {
    test(
      'parseProjectLatLng parses decimal and hemisphere coordinates safely',
      () {
        final standard = parseProjectLatLng('24.7136, 46.6753');
        expect(standard?.latitude, closeTo(24.7136, 0.0001));
        expect(standard?.longitude, closeTo(46.6753, 0.0001));

        final dms = parseProjectLatLng('24.7136° N, 46.6753° E');
        expect(dms?.latitude, closeTo(24.7136, 0.0001));
        expect(dms?.longitude, closeTo(46.6753, 0.0001));

        final southWest = parseProjectLatLng('33.8688° S, 151.2093° W');
        expect(southWest?.latitude, closeTo(-33.8688, 0.0001));
        expect(southWest?.longitude, closeTo(-151.2093, 0.0001));

        expect(parseProjectLatLng(null), isNull);
        expect(parseProjectLatLng(''), isNull);
        expect(parseProjectLatLng('0, 0'), isNull);
        expect(parseProjectLatLng('95.0, 46.0'), isNull);
      },
    );

    testWidgets(
      'renders OSM FlutterMap when coordinates exist and pending card when null',
      (tester) async {
        rootBundle.evict('assets/lang/ar.json');
        await tester.pumpWidget(
          EasyLocalization(
            key: const ValueKey('osm-location-test'),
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
                home: const Scaffold(
                  body: SingleChildScrollView(
                    child: Column(
                      children: [
                        ProjectLocation(
                          coordinates: '24.7136, 46.6753',
                          address: 'الروضة , الرياض',
                        ),
                        ProjectLocation(coordinates: null, address: 'الشفاء'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.text('24.71360, 46.67530'), findsOneWidget);
        expect(find.text('© OpenStreetMap'), findsOneWidget);
        expect(find.text('فتح في الخريطة'), findsOneWidget);
        expect(find.text('الشفاء'), findsOneWidget);
        expect(
          find.text('سيتم تحديد الموقع على الخريطة عند تأكيد زيارة الفحص'),
          findsOneWidget,
        );
      },
    );
  });

  group('ProjectLocation (OpenStreetMap)', () {
    test(
      'parseProjectLatLng parses decimal and hemisphere coordinates safely',
      () {
        final standard = parseProjectLatLng('24.7136, 46.6753');
        expect(standard?.latitude, closeTo(24.7136, 0.0001));
        expect(standard?.longitude, closeTo(46.6753, 0.0001));

        final dms = parseProjectLatLng('24.7136° N, 46.6753° E');
        expect(dms?.latitude, closeTo(24.7136, 0.0001));
        expect(dms?.longitude, closeTo(46.6753, 0.0001));

        final southWest = parseProjectLatLng('33.8688° S, 151.2093° W');
        expect(southWest?.latitude, closeTo(-33.8688, 0.0001));
        expect(southWest?.longitude, closeTo(-151.2093, 0.0001));

        expect(parseProjectLatLng(null), isNull);
        expect(parseProjectLatLng(''), isNull);
        expect(parseProjectLatLng('0, 0'), isNull);
        expect(parseProjectLatLng('95.0, 46.0'), isNull);
      },
    );

    testWidgets(
      'renders OSM FlutterMap when coordinates exist and pending card when null',
      (tester) async {
        rootBundle.evict('assets/lang/ar.json');
        await tester.pumpWidget(
          EasyLocalization(
            key: const ValueKey('osm-location-test'),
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
                home: const Scaffold(
                  body: SingleChildScrollView(
                    child: Column(
                      children: [
                        ProjectLocation(
                          coordinates: '24.7136, 46.6753',
                          address: 'الروضة , الرياض',
                        ),
                        ProjectLocation(coordinates: null, address: 'الشفاء'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.text('24.71360, 46.67530'), findsOneWidget);
        expect(find.text('© OpenStreetMap'), findsOneWidget);
        expect(find.text('فتح في الخريطة'), findsOneWidget);
        expect(find.text('الشفاء'), findsOneWidget);
        expect(
          find.text('سيتم تحديد الموقع على الخريطة عند تأكيد زيارة الفحص'),
          findsOneWidget,
        );
      },
    );
  });
}
