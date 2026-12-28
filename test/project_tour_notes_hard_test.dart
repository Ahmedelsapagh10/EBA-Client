import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/project/cubit/notes_cubit.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/presentation/screens/project_screen.dart';
import 'package:eba_client/features/project/presentation/widgets/inspection_loading.dart';
import 'package:eba_client/features/project/presentation/widgets/project_overview.dart';
import 'package:eba_client/features/project/presentation/widgets/note_card.dart';
import 'package:eba_client/features/project/presentation/widgets/note_matrix.dart';
import 'package:eba_client/features/project/presentation/widgets/note_options.dart';
import 'package:eba_client/features/project/presentation/widgets/tour_fullscreen_screen.dart';
import 'package:eba_client/features/project/presentation/widgets/tour_panorama_overlays.dart';
import 'package:eba_client/features/project/presentation/widgets/tour_panorama_view.dart';
import 'package:eba_client/features/project/presentation/widgets/tour_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 1x1 transparent PNG so network images decode cleanly in widget tests.
final _transparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _FakeImageHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _FakeHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_transparentPng).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _PanoramaImageStream extends ImageStreamCompleter {
  void fail() => reportError(exception: StateError('Image unavailable'));

  void succeed() {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(Colors.white, BlendMode.src);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(4, 2);
    picture.dispose();
    setImage(ImageInfo(image: image));
  }
}

Future<_PanoramaImageStream> _primePanorama(String url) async {
  final provider = TourPanoramaView.imageProvider(url);
  final key = await provider.obtainKey(ImageConfiguration.empty);
  final cache = PaintingBinding.instance.imageCache;
  final stream = _PanoramaImageStream();
  final listener = ImageStreamListener(
    (image, _) => image.dispose(),
    onError: (_, _) {},
  );
  stream.addListener(listener);
  cache.evict(key);
  cache.putIfAbsent(key, () => stream);
  addTearDown(() {
    cache.evict(key);
    stream.removeListener(listener);
  });
  return stream;
}

class _FailingPanoramaCache implements BaseCacheManager {
  final evictions = <String>[];
  final downloads = <String>[];

  @override
  Future<void> removeFile(String key) async => evictions.add(key);

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    downloads.add(url);
    return Stream.error(StateError('Image unavailable'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProjectApi implements BaseApiConsumer {
  final requests = <String>[];
  Completer<void>? ticketsGate;
  Completer<void>? spacesGate;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    expect(path, EndPoints.projectSpacesUrl);
    requests.add(path);
    await spacesGate?.future;
    return _spacesResponse();
  }

  Map<String, dynamic> _spacesResponse() {
    return {
      'data': [
        {
          'id': 501,
          'project_id': 83,
          'space_name': 'غرفة المعيشة',
          'floor_name': 'الدور الأرضي',
          'building_name': 'المبنى الرئيسي',
          'space_area': '43.00',
          'ceiling_height': '3.10',
          'images_name_360': [],
          'data_360': {
            'space_uid': 'uid-living',
            'images': [
              {
                'image_id': 2001,
                'image_url': 'https://cdn.example.com/living.webp',
                'image_name': 'living.webp',
                'is_default': true,
                'image_order': 1,
                'default_view': {'yaw': 0, 'pitch': 0},
                'entrances': [
                  {
                    'type': 'space_entrance',
                    'hotspot': {'yaw': 40.6, 'pitch': 10.5},
                    'target_view': {'fov': 90, 'yaw': 25, 'pitch': 5},
                    'target_label': 'المطبخ',
                    'connection_id': 2,
                    'source_image_id': 2001,
                    'target_image_id': 3001,
                    'source_space_uid': 'uid-living',
                    'target_space_uid': 'uid-kitchen',
                  },
                ],
                'reached_from': [],
              },
              {
                'image_id': 2002,
                'image_url': 'https://cdn.example.com/living-second.webp',
                'image_order': 2,
                'default_view': {'yaw': 20, 'pitch': 0},
              },
            ],
          },
          'tickets': [
            {
              'id': 701,
              'ticket_code': 'T-701',
              'description': 'خدش واضح في إطار الباب الخشبي',
              'point_360': {
                'fov': 90,
                'yaw': -45.0,
                'pitch': 5.0,
                'image_id': 2001,
                'image_url': 'https://cdn.example.com/living.webp',
                'space_uid': 'uid-living',
                'image_name': 'living.webp',
                'image_order': 1,
              },
              'order': 1,
              'report_id': 103,
              'specialization': {
                'id': 2,
                'name': 'ملاحظات الأبواب',
                'name_en': 'Doors',
                'name_ar': 'ملاحظات الأبواب',
                'group_id': 1,
              },
              'degree': {
                'id': 1,
                'name': 'High',
                'name_ar': 'مرتفع',
                'ticket_type': 'report',
                'color': '#BC2D20',
              },
              'report_degree': {
                'id': 1,
                'name': 'High',
                'name_ar': 'مرتفع',
                'ticket_type': 'report',
                'color': '#BC2D20',
              },
              'confirmation_degree': {
                'id': 10,
                'name': 'Rectified',
                'name_ar': 'تم الإصلاح',
                'ticket_type': 'confirmation',
                'color': '#16A34A',
              },
              'created_at': '2026-12-23 13:57:25',
            },
            {
              'id': 702,
              'ticket_code': 'T-702',
              'description': 'تفاوت بسيط في مستوى السيراميك',
              'point_360': {
                'fov': 90,
                'yaw': 35.0,
                'pitch': -5.0,
                'image_id': 2001,
                'image_url': 'https://cdn.example.com/living.webp',
                'space_uid': 'uid-living',
                'image_name': 'living.webp',
                'image_order': 1,
              },
              'order': 2,
              'report_id': 103,
              'specialization': {
                'id': 2,
                'name': 'ملاحظات الأبواب',
                'name_en': 'Doors',
                'name_ar': 'ملاحظات الأبواب',
                'group_id': 1,
              },
              'degree': {
                'id': 2,
                'name': 'Medium',
                'name_ar': 'متوسط',
                'ticket_type': 'report',
                'color': '#C08018',
              },
              'report_degree': {
                'id': 2,
                'name': 'Medium',
                'name_ar': 'متوسط',
                'ticket_type': 'report',
                'color': '#C08018',
              },
              'confirmation_degree': null,
              'created_at': '2026-12-23 13:57:25',
            },
          ],
        },
        {
          'id': 502,
          'project_id': 83,
          'space_name': 'المطبخ',
          'floor_name': 'الدور الأرضي',
          'building_name': 'المبنى الرئيسي',
          'space_area': '18.00',
          'ceiling_height': null,
          'images_name_360': [],
          'data_360': null,
          'tickets': [
            {
              'id': 703,
              'ticket_code': 'T-703',
              'description': 'تسريب خفيف أسفل الحوض',
              'point_360': null,
              'order': 3,
              'report_id': 103,
              'specialization': {
                'id': 11,
                'name': 'ملاحظات السباكة',
                'name_en': 'Plumbing',
                'name_ar': 'ملاحظات السباكة',
                'group_id': 3,
              },
              'degree': {
                'id': 3,
                'name': 'Minor',
                'name_ar': 'طفيف',
                'ticket_type': 'report',
                'color': '#3C7FB5',
              },
              'report_degree': {
                'id': 3,
                'name': 'Minor',
                'name_ar': 'طفيف',
                'ticket_type': 'report',
                'color': '#3C7FB5',
              },
              'confirmation_degree': null,
              'created_at': '2026-12-23 13:57:25',
            },
          ],
        },
      ],
      'meta': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 2},
      'success': true,
      'code': 200,
    };
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    requests.add(path);
    if (path == EndPoints.projectTicketsUrl) {
      expect(queryParameters, {'project_uuid': _project83().apiUuid});
      await ticketsGate?.future;
      return {
        'data': [
          for (final space in (_spacesResponse()['data'] as List).cast<Map>())
            for (final ticket in (space['tickets'] as List).cast<Map>())
              {
                ...ticket,
                'project_space_id': space['id'],
                'project_space': space,
              },
        ],
        'success': true,
      };
    }
    expect(path, EndPoints.inspection.url);
    return {
      'data': {
        'project_overview_details': {
          'id': 83,
          'uuid': 'cad8a88d-5b44-4e3c-baaf-9cbc73c2f83e',
          'project_name': 'فيلا اختبار 83',
          'package_name': 'المتقدمة',
          'district_name': 'العبله',
          'location': {'address': 'العبله , الرياض', 'coordinates': null},
          'current_project_step': {
            'key': 'inspection_report',
            'title': 'تقرير الفحص',
            'order': 3,
            'status': 'in_progress',
            'status_label': 'قيد التنفيذ',
          },
          'project_steps': const [],
        },
        'summary_of_technical_notes': {
          'total_observations': 3,
          'high_severity_count': {
            'high_severity_count': 1,
            'degree_color': '#BC2D20',
          },
          'medium_severity_count': {
            'medium_severity_count': 1,
            'degree_color': '#C08018',
          },
          'low_severity_count': {
            'low_severity_count': 1,
            'degree_color': '#3C7FB5',
          },
          'rectified_ratio': {'rectified_ratio': 0, 'degree_color': null},
          'partially_rectified_ratio': {
            'partially_rectified_ratio': 0,
            'degree_color': null,
          },
          'not_rectified_ratio': {
            'not_rectified_ratio': 0,
            'degree_color': null,
          },
        },
        'technical_notes_details': {
          'summary_of_floor': const [],
          'summary_of_specialization': const [],
          'summary_of_degree': const [],
          'summary_of_confirmation_visit': const [],
        },
      },
      'success': true,
      'code': 200,
    };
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

InspectionProject _project83() => InspectionProject.fromJson({
  'id': 83,
  'uuid': 'cad8a88d-5b44-4e3c-baaf-9cbc73c2f83e',
  'project_name': 'فيلا اختبار 83',
  'package_name': 'المتقدمة',
  'address': 'العبله , الرياض',
  'district_name': 'العبله',
  'tickets_count': 3,
  'current_project_step': {
    'key': 'inspection_report',
    'title': 'تقرير الفحص',
    'order': 3,
    'status': 'in_progress',
    'status_label': 'قيد التنفيذ',
  },
  'project_steps': const [],
});

Future<void> _pumpArabicIphone17Pro(
  WidgetTester tester, {
  required Widget child,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  rootBundle.evict('assets/lang/ar.json');

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/lang',
      startLocale: const Locale('ar'),
      saveLocale: false,
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          theme: AppTheme.lightTheme,
          home: child,
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    HttpOverrides.global = _FakeImageHttpOverrides();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('iPhone 17 Pro (393x852 Arabic RTL) — Notes & Tour hard tests', () {
    Future<ProjectCubit> openFullscreen(WidgetTester tester) async {
      final cubit = ProjectCubit(
        MainRepo(api: _FakeProjectApi()),
        _project83(),
      );
      final notesCubit = NotesCubit();
      addTearDown(cubit.close);
      addTearDown(notesCubit.close);
      await cubit.load('ar', initialTab: ProjectTab.tour);
      await _pumpArabicIphone17Pro(
        tester,
        settle: false,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: notesCubit),
          ],
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => TourFullscreenScreen.open(context),
                child: const Text('Open tour'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open tour'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      return cubit;
    }

    testWidgets(
      'fullscreen handles a cached error and retries the same image',
      (tester) async {
        const firstUrl = 'https://cdn.example.com/living.webp';
        final previousCache = CachedNetworkImageProvider.defaultCacheManager;
        final cache = _FailingPanoramaCache();
        CachedNetworkImageProvider.defaultCacheManager = cache;
        addTearDown(
          () => CachedNetworkImageProvider.defaultCacheManager = previousCache,
        );
        (await _primePanorama(firstUrl)).fail();

        await openFullscreen(tester);
        await tester.pump();
        expect(find.text('تعذّر تحميل صورة الجولة 360°'), findsOneWidget);
        expect(find.byType(PanoramaViewer), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(cache.evictions, [firstUrl]);
        expect(cache.downloads, [firstUrl]);
        expect(find.text('تعذّر تحميل صورة الجولة 360°'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('fullscreen scene switching ignores a stale image failure', (
      tester,
    ) async {
      final first = await _primePanorama('https://cdn.example.com/living.webp');
      final second = await _primePanorama(
        'https://cdn.example.com/living-second.webp',
      );
      final cubit = await openFullscreen(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final inactiveChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'مشهد 2'),
      );
      expect(inactiveChip.color?.resolve({}), const Color(0xFF243449));
      expect(inactiveChip.labelStyle?.color, Colors.white70);
      expect(
        tester.widget<Text>(find.text('1 / 2')).textDirection,
        ui.TextDirection.ltr,
      );

      await tester.tap(find.text('مشهد 2'));
      await tester.pump();
      first.fail();
      second.succeed();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(cubit.state.activeImageId, 2002);
      expect(find.byType(PanoramaViewer), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('تعذّر تحميل صورة الجولة 360°'), findsNothing);
      expect(tester.takeException(), isNull);

      cubit.chooseRoom(cubit.state.inspection!.rooms[1]);
      await tester.pump();
      expect(
        find.text('لا توجد صور 360° مضافة لهذه المساحة بعد'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(TourFullscreenScreen), findsNothing);
    });

    testWidgets('a stalled panorama stops loading and offers retry', (
      tester,
    ) async {
      await _primePanorama('https://cdn.example.com/living.webp');
      await openFullscreen(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(seconds: 31));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loads details first and starts each tab once on demand', (
      tester,
    ) async {
      final api = _FakeProjectApi()
        ..ticketsGate = Completer<void>()
        ..spacesGate = Completer<void>();
      final projectCubit = ProjectCubit(MainRepo(api: api), _project83());
      final notesCubit = NotesCubit();
      addTearDown(projectCubit.close);
      addTearDown(notesCubit.close);
      await projectCubit.load('ar');
      expect(api.requests, [EndPoints.inspection.url]);

      await _pumpArabicIphone17Pro(
        tester,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: projectCubit),
            BlocProvider.value(value: notesCubit),
          ],
          child: const ProjectScreen(),
        ),
      );
      expect(find.byType(ProjectOverview), findsOneWidget);

      Finder destination(String label) =>
          find.widgetWithText(NavigationDestination, label);
      await tester.tap(destination('الملاحظات'));
      await tester.pump();
      expect(find.byType(InspectionLoading), findsOneWidget);
      expect(api.requests, [
        EndPoints.inspection.url,
        EndPoints.projectTicketsUrl,
      ]);

      await tester.tap(destination('نظرة عامة'));
      await tester.pump();
      expect(find.byType(ProjectOverview), findsOneWidget);
      await tester.tap(destination('الملاحظات'));
      await tester.pump();
      expect(
        api.requests.where((path) => path == EndPoints.projectTicketsUrl),
        hasLength(1),
      );

      await tester.tap(destination('الجولة'));
      await tester.pump();
      expect(find.byType(InspectionLoading), findsOneWidget);
      expect(api.requests, [
        EndPoints.inspection.url,
        EndPoints.projectTicketsUrl,
        EndPoints.projectSpacesUrl,
      ]);
      api.ticketsGate!.complete();
      await tester.pump();
      expect(projectCubit.state.tab, ProjectTab.tour);
      expect(find.byType(InspectionLoading), findsOneWidget);
      api.spacesGate!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(TourView), findsOneWidget);
      expect(projectCubit.state.activeScenePinnedNotes, isNotEmpty);

      await tester.tap(destination('الملاحظات'));
      await tester.pumpAndSettle();
      expect(projectCubit.state.inspection!.notes, hasLength(3));
      await tester.tap(destination('الجولة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(api.requests, hasLength(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Notes Matrix shows الإجمالي (not الإجمالي شامل الضريبة), dynamic specialty ملاحظات الأبواب, and drills down cleanly',
      (tester) async {
        final repo = MainRepo(api: _FakeProjectApi());
        final project = _project83();
        final projectCubit = ProjectCubit(repo, project);
        final notesCubit = NotesCubit();
        addTearDown(() async {
          await projectCubit.close();
          await notesCubit.close();
        });
        await projectCubit.load('ar');
        await projectCubit.tab(ProjectTab.notes);
        final inspection = projectCubit.state.inspection!;
        notesCubit.view(NotesView.matrix);

        await _pumpArabicIphone17Pro(
          tester,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: projectCubit),
              BlocProvider.value(value: notesCubit),
            ],
            child: Scaffold(body: NoteMatrix(notes: inspection.notes)),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('الإجمالي'), findsAtLeastNWidgets(2));
        expect(find.text('الإجمالي شامل الضريبة'), findsNothing);
        expect(find.text('ملاحظات الأبواب'), findsOneWidget);
        expect(find.text('ملاحظات السباكة'), findsOneWidget);
        expect(find.text('معماري'), findsNothing);

        // Tap the cell for غرفة المعيشة × ملاحظات الأبواب (count = 2)
        final cellFinder = find.text('2').first;
        await tester.ensureVisible(cellFinder);
        await tester.pumpAndSettle();
        await tester.tap(cellFinder);
        await tester.pumpAndSettle();

        expect(notesCubit.state.view, NotesView.list);
        expect(notesCubit.state.filters['specialty'], {'spec_2'});
        final filtered = notesCubit.state.apply(
          inspection.notes,
          (s) => s.tr(),
        );
        expect(filtered.length, 2);
        expect(filtered.every((n) => n.specialtyKey == 'spec_2'), isTrue);
      },
    );

    testWidgets(
      'Notes Tree, List, Filter Sheet, showNote deduplication, and Floating Selection Bar work with zero overflow',
      (tester) async {
        final repo = MainRepo(api: _FakeProjectApi());
        final project = _project83();
        final projectCubit = ProjectCubit(repo, project);
        final notesCubit = NotesCubit();
        addTearDown(() async {
          await projectCubit.close();
          await notesCubit.close();
        });
        await projectCubit.load('ar');
        await projectCubit.tab(ProjectTab.notes);
        final inspection = projectCubit.state.inspection!;

        await _pumpArabicIphone17Pro(
          tester,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: projectCubit),
              BlocProvider.value(value: notesCubit),
            ],
            child: const ProjectScreen(),
          ),
        );

        expect(tester.takeException(), isNull);

        // Switch to list view and verify dynamic specialty + outcome badges
        notesCubit.view(NotesView.list);
        await tester.pumpAndSettle();

        expect(find.text('ملاحظات الأبواب'), findsAtLeastNWidgets(2));
        expect(find.text('ملاحظات السباكة'), findsOneWidget);
        expect(find.text('تم الإصلاح'), findsOneWidget);
        expect(find.text('T-701'), findsOneWidget);

        // Open note detail bottom sheet and verify identical title/description is NOT duplicated
        await tester.tap(find.text('T-701'));
        await tester.pumpAndSettle();
        final sheetDescMatches = find.text('خدش واضح في إطار الباب الخشبي');
        // Once inside the sheet + once behind it in the list = 2 (never 3!)
        expect(sheetDescMatches, findsNWidgets(2));

        // Close bottom sheet
        await tester.tap(find.byTooltip('إغلاق'));
        await tester.pumpAndSettle();

        // Select a note -> floating navy selection bar appears without overflow
        notesCubit.select([inspection.notes.first]);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('إلغاء'), findsOneWidget);
        notesCubit.clear();
        await tester.pumpAndSettle();

        // Open filter sheet -> outcome filter appears even when confirmationReport == null
        // and dynamic specialty chip shows item count
        await tester.tap(find.byIcon(Icons.filter_alt_outlined));
        await tester.pumpAndSettle();
        expect(find.text('ملاحظات الأبواب (2)'), findsOneWidget);
        expect(find.text('ملاحظات السباكة (1)'), findsOneWidget);
        expect(find.text('نتيجة الزيارة التأكيدية'), findsOneWidget);

        // Filter by dynamic specialty -> ActiveNoteFilters renders Arabic label, not raw key
        await tester.tap(find.text('ملاحظات الأبواب (2)'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.close).last);
        await tester.pumpAndSettle();

        expect(find.byType(ActiveNoteFilters), findsOneWidget);
        expect(find.text('spec_2'), findsNothing);
        expect(find.text('ملاحظات الأبواب'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'Tour view renders 360° HTML layout + LTR rotation arrows + non-360° room switch cleanly on iPhone 17 Pro',
      (tester) async {
        final repo = MainRepo(api: _FakeProjectApi());
        final project = _project83();
        final projectCubit = ProjectCubit(repo, project);
        final notesCubit = NotesCubit();
        addTearDown(() async {
          await projectCubit.close();
          await notesCubit.close();
        });
        await projectCubit.load('ar');
        await projectCubit.tab(ProjectTab.tour);
        final inspection = projectCubit.state.inspection!;

        await _pumpArabicIphone17Pro(
          tester,
          settle: false,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: projectCubit),
              BlocProvider.value(value: notesCubit),
            ],
            child: Scaffold(
              body: BlocBuilder<ProjectCubit, ProjectState>(
                builder: (_, state) => TourView(state: state),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);

        // Circular compass badge present on 360° space
        expect(find.byType(TourCompassBadge), findsOneWidget);

        // Physical left/right rotation arrow buttons stay inside Directionality.ltr in Arabic RTL
        final rotateButtons = find.byType(TourRotateArrowButton);
        expect(rotateButtons, findsNWidgets(2));
        for (final element in rotateButtons.evaluate()) {
          final innerDir = find.descendant(
            of: find.byWidget(element.widget),
            matching: find.byType(Directionality),
          );
          expect(innerDir, findsOneWidget);
          final dirWidget = tester.widget<Directionality>(innerDir);
          expect(dirWidget.textDirection, ui.TextDirection.ltr);
        }

        // Observation cards inside TourView hide selection checkbox (showCheckbox: false)
        final tourNoteCards = tester.widgetList<NoteCard>(
          find.byType(NoteCard),
        );
        expect(tourNoteCards, isNotEmpty);
        expect(tourNoteCards.every((c) => !c.showCheckbox), isTrue);

        // Switch to non-360° space (المطبخ) -> renders clean non-360° card
        projectCubit.chooseRoom(inspection.rooms[1]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(tester.takeException(), isNull);
        expect(find.text('المطبخ'), findsAtLeastNWidgets(1));
        expect(
          find.text('لا توجد صور 360° مضافة لهذه المساحة بعد'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Tour overlays: TourEntranceHotspot uses RTL-aware arrow_forward and TourNotePin animates & disposes cleanly',
      (tester) async {
        final repo = MainRepo(api: _FakeProjectApi());
        final project = _project83();
        final projectCubit = ProjectCubit(repo, project);
        addTearDown(projectCubit.close);
        await projectCubit.load('ar', initialTab: ProjectTab.tour);
        final note = projectCubit.state.inspection!.notes.first;

        await _pumpArabicIphone17Pro(
          tester,
          settle: false,
          child: Scaffold(
            body: Column(
              children: [
                TourEntranceHotspot(
                  label: 'الانتقال إلى المطبخ',
                  differentFloor: false,
                  onTap: () {},
                ),
                TourNotePin(note: note, focused: true, onTap: () {}),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
        expect(find.text('الانتقال إلى المطبخ'), findsOneWidget);
        expect(find.text('701'), findsOneWidget);
      },
    );
  });
}
