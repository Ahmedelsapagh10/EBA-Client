import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/core/widgets/custom_button.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/project/cubit/notes_cubit.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';
import 'package:eba_client/features/project/presentation/screens/pdf_report_viewer_screen.dart';
import 'package:eba_client/features/project/presentation/screens/project_screen.dart';
import 'package:eba_client/features/project/presentation/screens/report_screen.dart';
import 'package:eba_client/features/project/presentation/widgets/partial_report_button.dart';
import 'package:eba_client/features/project/presentation/widgets/project_archive_button.dart';
import 'package:eba_client/features/project/presentation/widgets/project_cover.dart';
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
    if (path == EndPoints.projectTicketsUrl) throw const FetchDataException();
    lastPostPath = path;
    lastPostBody = body;
    return response;
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async => {
    'data': const <dynamic>[],
    'meta': {'current_page': 1, 'last_page': 1},
    'success': true,
    'code': 200,
  };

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

  test(
    'creates a partial report and reads the requested PDF from details',
    () async {
      final api = _FakeApi({'success': true});
      final repo = MainRepo(api: api);
      await repo.createPartialInspectionReport('project-uuid', {27, 33334});
      expect(
        api.lastPostPath,
        '${EndPoints.baseUrl}create-partial-inspection-report-for-project/project-uuid',
      );
      expect(api.lastPostBody, {
        'ticket_ids': [27, 33334],
      });

      api.response = {
        'data': {
          'technical_notes_details': {
            'partial_eba_report_url': {
              'pdf_ar': null,
              'pdf_en': 'https://example.org/report-en.pdf',
            },
          },
        },
        'success': true,
      };
      final en = Uri.parse('https://example.org/report-en.pdf');
      final ar = Uri.parse('https://example.org/report-ar.pdf');
      expect(await repo.getPartialInspectionReportUrls('project-uuid', 'ar'), [
        en,
      ]);

      final pdfs = <String, String>{
        'pdf_ar': ar.toString(),
        'pdf_en': en.toString(),
      };
      api.response = {
        'data': {'partial_eba_report_url': pdfs},
      };
      expect(await repo.getPartialInspectionReportUrls('project-uuid', 'ar'), [
        ar,
        en,
      ]);
      expect(await repo.getPartialInspectionReportUrls('project-uuid', 'en'), [
        en,
        ar,
      ]);

      pdfs['pdf_en'] = 'invalid-url';
      expect(await repo.getPartialInspectionReportUrls('project-uuid', 'en'), [
        ar,
      ]);
      expect(api.lastPostPath, EndPoints.inspection.url);
      expect(api.lastPostBody, {'project_uuid': 'project-uuid'});
    },
  );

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

  testWidgets('overview cover fills its width and gives the name its own row', (
    tester,
  ) async {
    const project = InspectionProject(
      id: '#83',
      name: 'Project for test. Yehiaa 23/12',
      location: 'مصر',
      address: 'مصر',
      districtName: 'غزايل',
      propertyType: '',
      package: 'المتقدمة',
      status: InspectionStatus.inspectionApproved,
      image: 'assets/images/hittin_villa.jpg',
    );
    rootBundle.evict('assets/lang/ar.json');
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar')],
        startLocale: const Locale('ar'),
        saveLocale: false,
        path: 'assets/lang',
        child: Builder(
          builder: (context) => MaterialApp(
            theme: AppTheme.darkTheme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: const Center(
                  child: SizedBox(
                    width: 292,
                    child: ProjectOverviewCover(project: project),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cover = find.byType(ProjectOverviewCover);
    final photo = find.descendant(of: cover, matching: find.byType(Image));
    final name = find.text(project.name);
    final package = find.text('باقة المتقدمة');
    final location = find.text('غزايل');
    expect(find.text('مصر'), findsNothing);
    expect(tester.widget<Image>(photo).fit, BoxFit.cover);
    expect(tester.getSize(photo).width, tester.getSize(cover).width);
    expect(tester.widget<Text>(name).textDirection, TextDirection.ltr);
    expect(tester.widget<Text>(name).maxLines, 2);
    expect(
      tester.getTopLeft(name).dy,
      greaterThan(tester.getBottomLeft(photo).dy),
    );
    expect(
      tester.getCenter(location).dy,
      closeTo(tester.getCenter(package).dy, 1),
    );
    expect(
      tester.getCenter(location).dx,
      greaterThan(tester.getCenter(package).dx),
    );
    expect(
      tester.getTopLeft(package).dy,
      greaterThan(tester.getBottomLeft(name).dy),
    );
    expect(tester.takeException(), isNull);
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
    for (final (title, hint) in [
      ('طلب الفحص', 'طلب الفحص مكتمل'),
      ('زيارة الفحص', 'زيارة الفحص قيد الانتظار'),
    ]) {
      await tester.longPress(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text(hint), findsOneWidget);
    }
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
      await tester.scrollUntilVisible(
        find.text('توزيع الملاحظات'),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('overview')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('توزيع الملاحظات'), findsOneWidget);
      expect(find.text('حسب التخصص'), findsOneWidget);
      expect(find.text('حسب الأدوار'), findsOneWidget);
      expect(find.text('الملاحظات الإنشائية'), findsOneWidget);

      await tester.tap(find.text('حسب الأدوار'));
      await tester.pumpAndSettle();
      expect(find.text('Building 1 · Ground Floor'), findsOneWidget);
      expect(find.text("Women's Majlis 1"), findsOneWidget);
      expect(find.text('3'), findsAtLeastNWidgets(1));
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

    test(
      'createPartialInspectionReport parses async generating message and nullable files lists',
      () async {
        const expectedMessage =
            'Your report is being generated. Please wait a few moments. You will be notified once it is ready.';
        final api = _FakeApi({
          'message': expectedMessage,
          'files': {
            'ar': [null, null],
            'en': [null, null],
          },
          'success': true,
          'code': 200,
        });
        final repo = MainRepo(api: api);

        final generating = await repo.createPartialInspectionReport(
          'project-uuid',
          {101, 102},
          language: 'ar',
        );
        expect(generating.message, expectedMessage);
        expect(generating.hasFilesField, isTrue);
        expect(generating.urls, isEmpty);

        api.response = {
          'message': 'Ready',
          'files': {
            'ar': [null, 'https://example.org/partial-ar.pdf'],
            'en': ['https://example.org/partial-en.pdf'],
          },
          'success': true,
          'code': 200,
        };
        final readyAr = await repo.createPartialInspectionReport(
          'project-uuid',
          {101},
          language: 'ar',
        );
        expect(readyAr.urls, [
          Uri.parse('https://example.org/partial-ar.pdf'),
          Uri.parse('https://example.org/partial-en.pdf'),
        ]);
      },
    );

    testWidgets(
      'PartialReportButton shows backend generating message to the user',
      (tester) async {
        const expectedMessage =
            'Your report is being generated. Please wait a few moments. You will be notified once it is ready.';
        final api = _PartialReportWidgetApi(expectedMessage);
        final repo = MainRepo(api: api);
        final project = InspectionProject.fromJson({
          'id': 83,
          'uuid': 'project-uuid-83',
          'project_name': 'Test Project',
          'address': 'الرياض',
        });
        final projectCubit = ProjectCubit(repo, project);
        final notesCubit = NotesCubit();
        addTearDown(() async {
          await projectCubit.close();
          await notesCubit.close();
        });
        await projectCubit.load('ar', initialTab: ProjectTab.notes);
        final firstNote = projectCubit.state.inspection!.notes.first;
        notesCubit.select([firstNote]);

        rootBundle.evict('assets/lang/ar.json');
        await tester.pumpWidget(
          EasyLocalization(
            key: const ValueKey('partial-report-message-test'),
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
                    BlocProvider.value(value: projectCubit),
                    BlocProvider.value(value: notesCubit),
                  ],
                  child: Scaffold(
                    body: Center(
                      child: PartialReportButton(
                        selected: notesCubit.state.selected,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(PartialReportButton));
        await tester.pumpAndSettle();

        expect(find.text(expectedMessage), findsOneWidget);
        expect(api.partialCreateCalls, 1);
      },
    );

    testWidgets(
      'ProjectReportCard matches HTML styling, uses CustomButton for download, and opens PdfReportViewerScreen on eye tap',
      (tester) async {
        rootBundle.evict('assets/lang/ar.json');
        await tester.pumpWidget(
          EasyLocalization(
            key: const ValueKey('report-card-pdf-test'),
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
                  body: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      spacing: 10,
                      children: [
                        ProjectReportCard(
                          type: ReportType.inspection,
                          title: 'تقرير الفحص',
                          pendingDescription: 'يصدر بعد اعتماد زيارة الفحص',
                          projectId: '#83',
                          version: ReportVersion(
                            'v01',
                            DateTime(2026, 11, 6),
                            58,
                            reportUrl: 'https://example.org/eba-report-v01.pdf',
                          ),
                        ),
                        const ProjectReportCard(
                          type: ReportType.confirmation,
                          title: 'تقرير الزيارة التأكيدية',
                          pendingDescription: 'لم تتم الزيارة التأكيدية بعد',
                          projectId: '#83',
                          version: null,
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

        expect(find.text('تقرير الفحص'), findsOneWidget);
        expect(find.text('v01'), findsOneWidget);
        expect(find.textContaining('آخر نسخة معتمدة'), findsOneWidget);
        expect(find.text('لم تتم الزيارة التأكيدية بعد'), findsOneWidget);
        expect(find.byTooltip('معاينة التقرير'), findsOneWidget);
        expect(find.byTooltip('تحميل التقرير'), findsOneWidget);
        expect(find.byType(CustomButton), findsOneWidget);
        expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
        expect(find.byIcon(Icons.download_rounded), findsOneWidget);

        await tester.tap(find.byTooltip('معاينة التقرير'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(PdfReportViewerScreen), findsOneWidget);
      },
    );
  });
}

class _PartialReportWidgetApi implements BaseApiConsumer {
  _PartialReportWidgetApi(this.message);

  final String message;
  int partialCreateCalls = 0;

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    if (path == EndPoints.projectTicketsUrl) {
      expect(queryParameters, {'project_uuid': 'project-uuid-83'});
      return {
        'data': [
          {
            'id': 701,
            'ticket_code': 'T-701',
            'description': 'ملاحظة تجريبية',
            'project_space_id': 501,
            'project_space': {
              'id': 501,
              'project_id': 83,
              'space_name': 'غرفة المعيشة',
              'floor_name': 'الدور الأرضي',
              'building_name': 'المبنى الرئيسي',
            },
          },
        ],
        'success': true,
      };
    }
    if (path == EndPoints.inspection.url) {
      return _pendingProjectDetailsResponse();
    }
    if (path == EndPoints.createPartialInspectionReportUrl('project-uuid-83')) {
      partialCreateCalls++;
      return {
        'message': message,
        'files': {
          'ar': [null, null],
          'en': [null, null],
        },
        'success': true,
        'code': 200,
      };
    }
    throw UnimplementedError('Unexpected POST $path');
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError('Unexpected GET $path');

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
