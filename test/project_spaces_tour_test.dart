import 'package:dio/dio.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpacesFakeApi implements BaseApiConsumer {
  _SpacesFakeApi({
    required this.detailsResponse,
    required this.spacesPages,
    this.spacesError,
    this.ticketsResponse,
  });

  final dynamic detailsResponse;
  final Map<int, dynamic> spacesPages;
  final Exception? spacesError;
  final Map<String, dynamic>? ticketsResponse;
  Map<String, dynamic>? ticketQuery;
  final List<Map<String, dynamic>?> getQueries = [];

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    expect(path, EndPoints.projectSpacesUrl);
    getQueries.add(queryParameters);
    if (spacesError != null) throw spacesError!;
    final page = (queryParameters?['page'] as int?) ?? 1;
    return spacesPages[page] ??
        {
          'data': const <dynamic>[],
          'meta': {'current_page': page, 'last_page': 1},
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
    if (path == EndPoints.projectTicketsUrl) {
      ticketQuery = queryParameters;
      return ticketsResponse ?? (throw const FetchDataException());
    }
    expect(path, EndPoints.inspection.url);
    return detailsResponse;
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

Map<String, dynamic> _minimalDetails({
  int id = 83,
  String uuid = 'uuid-83',
}) => {
  'data': {
    'project_overview_details': {
      'id': id,
      'uuid': uuid,
      'project_name': 'Project #$id',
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
      'total_observations': 4,
      'high_severity_count': {
        'high_severity_count': 3,
        'degree_color': '#BC2D20',
      },
      'medium_severity_count': {
        'medium_severity_count': 0,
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
      'not_rectified_ratio': {'not_rectified_ratio': 0, 'degree_color': null},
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

Map<String, dynamic> _project83Page1() => {
  'data': [
    {
      'id': 177,
      'project_id': 83,
      'space_name': 'Roof 1',
      'floor_name': 'Roof Annex / Penthouse',
      'building_name': 'Building 3',
      'space_area': null,
      'ceiling_height': null,
      'images_name_360': [],
      'data_360': {
        'space_uid': 'uid-roof',
        'images': [
          {
            'image_id': 1001,
            'image_url': 'https://cdn.example.com/roof-1.webp',
            'image_name': 'roof-1.webp',
            'is_default': true,
            'image_order': 1,
            'default_view': {'yaw': 0, 'pitch': 0},
            'entrances': [
              {
                'type': 'image_connection',
                'hotspot': {'yaw': -32.7, 'pitch': -1.0},
                'target_view': {'fov': 90, 'yaw': 15, 'pitch': -2},
                'target_label': 'Roof 1',
                'connection_id': 1,
                'source_image_id': 1001,
                'target_image_id': 1002,
                'source_space_uid': 'uid-roof',
                'target_space_uid': 'uid-roof',
              },
            ],
            'reached_from': [],
          },
          {
            'image_id': 1002,
            'image_url': 'https://cdn.example.com/roof-2.webp',
            'image_name': 'roof-2.webp',
            'is_default': false,
            'image_order': 2,
            'default_view': {'yaw': 0, 'pitch': 0},
            'entrances': [
              {
                'type': 'image_connection',
                'hotspot': {'yaw': 147.3, 'pitch': -1.0},
                'target_view': {'fov': 90, 'yaw': 0, 'pitch': 0},
                'target_label': 'Roof 1',
                'connection_id': 1,
                'source_image_id': 1002,
                'target_image_id': 1001,
                'source_space_uid': 'uid-roof',
                'target_space_uid': 'uid-roof',
              },
            ],
            'reached_from': [],
          },
        ],
      },
      'tickets': [],
    },
    {
      'id': 170,
      'project_id': 83,
      'space_name': "Men's Majlis 1",
      'floor_name': 'Ground Floor',
      'building_name': 'Building 2',
      'space_area': '43.00',
      'ceiling_height': null,
      'images_name_360': [],
      'data_360': {
        'space_uid': 'uid-majlis',
        'images': [
          {
            'image_id': 2001,
            'image_url': 'https://cdn.example.com/majlis.webp',
            'image_name': 'majlis.webp',
            'is_default': true,
            'image_order': 1,
            'default_view': {'yaw': 0, 'pitch': 0},
            'entrances': [
              {
                'type': 'space_entrance',
                'hotspot': {'yaw': 40.6, 'pitch': 10.5},
                'target_view': {'fov': 90, 'yaw': 25, 'pitch': 5},
                'target_label': 'Bedroom 1',
                'connection_id': 2,
                'source_image_id': 2001,
                'target_image_id': 3001,
                'source_space_uid': 'uid-majlis',
                'target_space_uid': 'uid-bedroom',
              },
            ],
            'reached_from': [],
          },
        ],
      },
      'tickets': [
        {
          'id': 64,
          'ticket_code': null,
          'description': 'Breaking of concrete.',
          'point_360': {
            'fov': 90,
            'yaw': -84.8,
            'pitch': 10.9,
            'image_id': 2001,
            'image_url': 'https://cdn.example.com/majlis.webp',
            'space_uid': 'uid-majlis',
            'image_name': 'majlis.webp',
            'image_order': 1,
          },
          'order': 5,
          'report_id': 103,
          'specialization': {
            'id': 4,
            'name': 'الملاحظات الإنشائية',
            'name_en': 'Constructions',
            'name_ar': 'الملاحظات الإنشائية',
            'group_id': 2,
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
          'confirmation_degree': null,
          'created_at': '2026-12-23 13:57:25',
        },
        {
          'id': 66,
          'ticket_code': 'DOR-003',
          'description': 'Door frame damage.',
          'point_360': null,
          'order': 7,
          'report_id': 103,
          'specialization': {
            'id': 2,
            'name': 'ملاحظات الأبواب',
            'name_en': 'Doors',
            'name_ar': 'ملاحظات الأبواب',
            'group_id': 1,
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
  'meta': {'current_page': 1, 'last_page': 2, 'per_page': 2, 'total': 4},
  'success': true,
  'code': 200,
};

Map<String, dynamic> _project83Page2() => {
  'data': [
    {
      'id': 171,
      'project_id': 83,
      'space_name': 'Bedroom 1',
      'floor_name': 'Typical Floor 1',
      'building_name': 'Building 2',
      'space_area': '333.00',
      'ceiling_height': null,
      'images_name_360': [],
      'data_360': {
        'space_uid': 'uid-bedroom',
        'images': [
          {
            'image_id': 3001,
            'image_url': 'https://cdn.example.com/bedroom.webp',
            'image_name': 'bedroom.webp',
            'is_default': true,
            'image_order': 1,
            'default_view': {'yaw': 10, 'pitch': -4},
            'entrances': [],
            'reached_from': [
              {
                'type': 'space_entrance',
                'hotspot': {'yaw': 40.6, 'pitch': 10.5},
                'target_view': {'fov': 90, 'yaw': 25, 'pitch': 5},
                'target_label': 'Bedroom 1',
                'connection_id': 2,
                'source_image_id': 2001,
                'target_image_id': 3001,
                'source_space_uid': 'uid-majlis',
                'target_space_uid': 'uid-bedroom',
              },
            ],
          },
        ],
      },
      'tickets': [
        {
          'id': 67,
          'ticket_code': 'MEC-009',
          'description': 'Fire pump failure.',
          'point_360': {
            'fov': 90,
            'yaw': -5.6,
            'pitch': -7.5,
            'image_id': 3001,
            'image_url': 'https://cdn.example.com/bedroom.webp',
            'space_uid': 'uid-bedroom',
            'image_name': 'bedroom.webp',
            'image_order': 1,
          },
          'order': 8,
          'report_id': 103,
          'specialization': {
            'id': 8,
            'name': 'الأنظمة الميكانيكية و التكييف',
            'name_en': 'Mechanical & HVAC',
            'name_ar': 'الأنظمة الميكانيكية و التكييف',
            'group_id': 6,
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
          'confirmation_degree': null,
          'created_at': '2026-12-23 13:57:25',
        },
      ],
    },
    {
      'id': 164,
      'project_id': 83,
      'space_name': 'Master Bedroom 1',
      'floor_name': 'First Floor',
      'building_name': 'Building 1',
      'space_area': '44.00',
      'ceiling_height': null,
      'images_name_360': [],
      'data_360': null,
      'tickets': [
        {
          'id': 60,
          'ticket_code': 'MOI-004',
          'description': 'Missing grouting.',
          'point_360': null,
          'order': 1,
          'report_id': 103,
          'specialization': {
            'id': 5,
            'name': 'عزل ورطوبة',
            'name_en': 'Moisture & Waterproofing',
            'name_ar': 'عزل ورطوبة',
            'group_id': 3,
          },
          'degree': {
            'id': 5,
            'name': 'Rectified',
            'name_ar': 'تمت المعالجة',
            'ticket_type': 'confirmation',
            'color': null,
          },
          'report_degree': null,
          'confirmation_degree': null,
          'created_at': '2026-12-23 13:57:25',
        },
      ],
    },
  ],
  'meta': {'current_page': 2, 'last_page': 2, 'per_page': 2, 'total': 4},
  'success': true,
  'code': 200,
};

void main() {
  const seedProject = InspectionProject(
    id: '#83',
    uuid: 'cad8a88d-5b44-4e3c-baaf-9cbc73c2f83e',
    name: 'Project #83',
    location: 'العبله',
    propertyType: '',
    package: '',
    status: InspectionStatus.inspectionApproved,
  );

  group('MainRepo.getProjectSpaces & getInspection integration', () {
    test('uses ticket history and matches tickets to spaces by ID', () async {
      final api = _SpacesFakeApi(
        detailsResponse: _minimalDetails(),
        spacesPages: {1: _project83Page1(), 2: _project83Page2()},
        ticketsResponse: {
          'success': true,
          'data': [
            {
              'id': 200,
              'ticket_code': 'API-200',
              'project_space_id': 170,
              'description': 'From project/tickets',
              'point_360': {'image_id': 2001, 'yaw': -84, 'pitch': 10},
              'report_last_history': {
                'ticket_degree': {'name': 'High', 'name_ar': 'مرتفع'},
              },
              'confirmation_last_history': {
                'ticket_degree': {
                  'name': 'Rectified',
                  'name_ar': 'تمت المعالجة',
                },
              },
            },
          ],
        },
      );

      final inspection = await MainRepo(
        api: api,
      ).getInspection(seedProject.apiUuid, 'ar');

      expect(api.ticketQuery, {'project_uuid': seedProject.apiUuid});
      final note = inspection.notes.single;
      expect(note.ticketId, 200);
      expect(
        note.room,
        same(inspection.rooms.singleWhere((r) => r.id == '170')),
      );
      expect(note.room.has360, isTrue);
      expect(note.point360?.imageId, 2001);
      expect(note.severity, Severity.high);
      expect(note.outcome, Outcome.fixed);
    });

    test('keeps the tour when the Tickets response is empty', () async {
      final api = _SpacesFakeApi(
        detailsResponse: _minimalDetails(),
        spacesPages: {1: _project83Page1(), 2: _project83Page2()},
        ticketsResponse: {'success': true, 'data': []},
      );

      final inspection = await MainRepo(
        api: api,
      ).getInspection(seedProject.apiUuid, 'ar');

      expect(inspection.notes, isEmpty);
      expect(inspection.usesReal360Tour, isTrue);
    });

    test(
      'fetches all paginated space pages and parses 360 graph & tickets',
      () async {
        final api = _SpacesFakeApi(
          detailsResponse: _minimalDetails(),
          spacesPages: {1: _project83Page1(), 2: _project83Page2()},
        );
        final repo = MainRepo(api: api);

        final inspection = await repo.getInspection(seedProject.apiUuid, 'ar');

        expect(api.getQueries, [
          {'project_uuid': seedProject.apiUuid},
          {'project_uuid': seedProject.apiUuid, 'page': 2},
        ]);
        expect(inspection.rooms, hasLength(4));
        expect(inspection.notes, hasLength(4));
        expect(inspection.hasNotes, isTrue);
        expect(inspection.hasTour, isTrue);
        expect(inspection.usesReal360Tour, isTrue);
        expect(inspection.hasFloorPlan, isFalse);

        // Default tour room prioritizes a 360 room with pinned observations over empty Roof 1
        expect(inspection.defaultTourRoom?.name, "Men's Majlis 1");

        // Null ticket_code falls back to #id
        final concreteNote = inspection.notes.firstWhere(
          (n) => n.code == '#64',
        );
        expect(concreteNote.point360?.imageId, 2001);
        expect(concreteNote.point360?.yaw, closeTo(-84.8, 0.01));
        expect(concreteNote.specialtyLabel, 'الملاحظات الإنشائية');
        expect(concreteNote.serverSeverityColor?.toARGB32(), 0xFFBC2D20);

        // Ticket with degree.ticket_type == 'confirmation' & null report_degree/confirmation_degree
        final moiNote = inspection.notes.firstWhere((n) => n.code == 'MOI-004');
        expect(moiNote.outcome, Outcome.fixed);
        expect(moiNote.outcomeLabel, 'تمت المعالجة');
        expect(moiNote.room.has360, isFalse);

        // Dynamic specialty preserved for Doors
        final doorNote = inspection.notes.firstWhere(
          (n) => n.code == 'DOR-003',
        );
        expect(doorNote.specialtyLabel, 'ملاحظات الأبواب');
        expect(doorNote.specialtyKey, 'spec_2');
        expect(doorNote.point360, isNull);
      },
    );

    test(
      'keeps overview working when project-spaces fails with ServerException',
      () async {
        final api = _SpacesFakeApi(
          detailsResponse: _minimalDetails(id: 2, uuid: 'uuid-2'),
          spacesPages: const {},
          spacesError: const FetchDataException('timeout'),
        );
        final repo = MainRepo(api: api);

        final inspection = await repo.getInspection('uuid-2', 'ar');
        expect(inspection.project?.id, '#2');
        expect(inspection.rooms, isEmpty);
        expect(inspection.hasTour, isFalse);
        expect(inspection.hasNotes, isFalse);
      },
    );

    test(
      'tour loads on demand and handles empty spaces and spaces without 360',
      () async {
        final emptyApi = _SpacesFakeApi(
          detailsResponse: _minimalDetails(id: 100, uuid: 'uuid-100'),
          spacesPages: const {},
        );
        final emptyCubit = ProjectCubit(MainRepo(api: emptyApi), seedProject);
        addTearDown(emptyCubit.close);
        await emptyCubit.load('ar');
        expect(emptyApi.getQueries, isEmpty);
        expect(emptyApi.ticketQuery, isNull);
        expect(emptyCubit.state.tab, ProjectTab.overview);
        await emptyCubit.tab(ProjectTab.tour);
        expect(emptyCubit.state, isA<ProjectTourEmpty>());
        expect(emptyApi.getQueries, hasLength(1));
        expect(emptyApi.ticketQuery, isNull);

        final api = _SpacesFakeApi(
          detailsResponse: _minimalDetails(id: 2, uuid: 'uuid-2'),
          spacesPages: {
            1: {
              'data': [
                (_project83Page2()['data']
                    as List)[1], // Master Bedroom without data_360
              ],
              'meta': {'current_page': 1, 'last_page': 1},
              'success': true,
              'code': 200,
            },
          },
        );
        final repo = MainRepo(api: api);
        final cubit = ProjectCubit(repo, seedProject);
        addTearDown(cubit.close);

        await cubit.load('ar');
        expect(cubit.state.canOpenNotes, isTrue);
        expect(cubit.state.canOpenTour, isTrue);
        expect(cubit.state.canOpenPlan, isFalse);

        // Opening tour succeeds and selects the space even without data_360
        await cubit.tab(ProjectTab.tour);
        expect(cubit.state.tab, ProjectTab.tour);
        expect(cubit.state.room?.name, 'Master Bedroom 1');
        expect(cubit.state.activeScene, isNull);
        expect(cubit.state.spatialNotes.map((n) => n.code), ['MOI-004']);

        // Plan remains disabled
        cubit.tab(ProjectTab.plan);
        expect(cubit.state.tab, ProjectTab.tour);
      },
    );
  });

  group('ProjectCubit 360 tour navigation', () {
    test(
      'navigates space_entrance, reached_from back, image_connection, and focusNote',
      () async {
        final api = _SpacesFakeApi(
          detailsResponse: _minimalDetails(),
          spacesPages: {1: _project83Page1(), 2: _project83Page2()},
        );
        final repo = MainRepo(api: api);
        final cubit = ProjectCubit(repo, seedProject);
        addTearDown(cubit.close);

        await cubit.load('ar', initialTab: ProjectTab.tour);
        expect(cubit.state.tab, ProjectTab.tour);
        expect(cubit.state.room?.name, "Men's Majlis 1");
        expect(cubit.state.activeScene?.imageId, 2001);
        expect(cubit.state.activeScenePinnedNotes.map((n) => n.code), ['#64']);

        // Navigate forward via space_entrance to Bedroom 1 (dead-end room)
        final toBedroom = cubit.state.activeScene!.entrances.single;
        cubit.openConnection(toBedroom);
        expect(cubit.state.room?.name, 'Bedroom 1');
        expect(cubit.state.activeScene?.imageId, 3001);
        expect(cubit.state.cameraYaw, 25);
        expect(cubit.state.cameraPitch, 5);

        // Navigate back via reached_from (reverse: true)
        final backFromBedroom = cubit.state.activeScene!.reachedFrom.single;
        cubit.openConnection(backFromBedroom, reverse: true);
        expect(cubit.state.room?.name, "Men's Majlis 1");
        expect(cubit.state.activeScene?.imageId, 2001);

        // Switch to multi-image Roof 1 and navigate via image_connection
        final roof = cubit.state.inspection!.rooms.firstWhere(
          (r) => r.name == 'Roof 1',
        );
        cubit.chooseRoom(roof);
        expect(cubit.state.activeScene?.imageId, 1001);
        cubit.openConnection(cubit.state.activeScene!.entrances.single);
        expect(cubit.state.room?.name, 'Roof 1');
        expect(cubit.state.activeScene?.imageId, 1002);
        expect(cubit.state.cameraYaw, 15);
        expect(cubit.state.cameraPitch, -2);

        // Select scene image directly
        cubit.selectSceneImage(1001);
        expect(cubit.state.activeScene?.imageId, 1001);

        // Step through tourSequence jumps directly to pinned notes and updates yaw/pitch
        cubit.step(1);
        expect(cubit.state.focus?.code, '#64');
        expect(cubit.state.room?.name, "Men's Majlis 1");
        expect(cubit.state.cameraYaw, closeTo(-84.8, 0.01));
        expect(cubit.state.cameraPitch, closeTo(10.9, 0.01));

        cubit.step(1);
        expect(cubit.state.focus?.code, 'MEC-009');
        expect(cubit.state.room?.name, 'Bedroom 1');
        expect(cubit.state.cameraYaw, closeTo(-5.6, 0.01));
        expect(cubit.state.cameraPitch, closeTo(-7.5, 0.01));

        // Filter by dynamic backend specialty key (Doors -> spec_2)
        cubit.filterSpecialtyKey('spec_2');
        expect(cubit.state.sequence.map((n) => n.code), ['DOR-003']);
      },
    );
  });
}
