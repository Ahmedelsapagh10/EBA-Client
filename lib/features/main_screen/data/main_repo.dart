import '../../../core/api/base_api_consumer.dart';
import '../../../core/api/end_points.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/preferences/preferences.dart';
import '../../login/data/login_repo.dart';
import '../../project/data/model/inspection.dart';
import 'model/inspection_project.dart';

class MainRepo {
  MainRepo({BaseApiConsumer? api, LoginRepo? login})
    : _api = api,
      _login = login;

  final BaseApiConsumer? _api;
  final LoginRepo? _login;

  bool get supportsServerSearch => _api != null;
  bool get supportsDeferredProjectData => _api != null;

  Future<Portfolio> getProjects(String language, {String? search}) =>
      getProjectsPage(language, search: search);

  Future<Portfolio> getProjectsPage(
    String language, {
    String? search,
    int page = 1,
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.projects.unavailable;

    final term = search?.trim() ?? '';
    final query = <String, dynamic>{
      if (term.isNotEmpty) 'search': term,
      if (page > 1) 'page': page,
    };
    final response = await api.get(
      EndPoints.projectsUrl,
      queryParameters: query.isEmpty ? null : query,
    );
    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }

    final data = response['data'];
    if (data is! Map) {
      throw const FetchDataException();
    }

    final rawStats = data['stats'];
    final stats = rawStats is Map
        ? PortfolioStats.fromJson(
            rawStats is Map<String, dynamic>
                ? rawStats
                : Map<String, dynamic>.from(rawStats),
          )
        : null;

    final rawProjects = data['projects'];
    final items = rawProjects is Map ? rawProjects['data'] : rawProjects;
    if (items is! List || (page > 1 && rawProjects is! Map)) {
      throw const FetchDataException();
    }

    int? nextPage;
    int? resultCount;
    if (rawProjects is Map) {
      final meta = rawProjects['meta'];
      if (meta is! Map || meta['current_page'] != page) {
        throw const FetchDataException();
      }
      final lastPage = meta['last_page'];
      if (lastPage is! int || lastPage < page) {
        throw const FetchDataException();
      }
      if (page < lastPage) nextPage = page + 1;
      if (meta['total'] case final int total) resultCount = total;
    }

    final projects = items
        .whereType<Map>()
        .map(
          (item) => InspectionProject.fromJson(
            item is Map<String, dynamic>
                ? item
                : Map<String, dynamic>.from(item),
            language: language,
          ),
        )
        .toList();

    final user = _login?.session ?? await Preferences.instance.getUserModel();
    return Portfolio(
      name: user.name?.trim() ?? '',
      phone: user.mobile?.trim() ?? '',
      projects: projects,
      stats: stats,
      nextPage: nextPage,
      resultCount: resultCount,
    );
  }

  Future<InspectionProject?> findProject(
    String language,
    String reference, {
    bool Function()? isCurrent,
  }) async {
    var portfolio = await getProjects(language);
    while (isCurrent?.call() ?? true) {
      final match = portfolio.projectByReference(reference);
      final nextPage = portfolio.nextPage;
      if (match != null || nextPage == null) return match;
      portfolio = await getProjectsPage(language, page: nextPage);
    }
    return null;
  }

  Future<List<TourSpace>> getProjectSpaces(
    String projectId,
    String language,
  ) async {
    final api = _api;
    if (api == null) throw EndPoints.projectSpaces.unavailable;

    final spaces = <TourSpace>[];
    final seenIds = <int>{};
    var page = 1;
    var lastPage = 1;
    const maxPages = 50;

    while (page <= lastPage && page <= maxPages) {
      final response = await api.get(
        EndPoints.projectSpacesUrl,
        queryParameters: {
          'project_uuid': projectId,
          if (page > 1) 'page': page,
        },
      );
      if (response is! Map || response['success'] == false) {
        throw FetchDataException(
          response is Map ? response['message']?.toString() : null,
        );
      }

      final rawData = response['data'];
      if (rawData is! List) {
        throw const FetchDataException();
      }

      for (final item in rawData) {
        final parsed = TourSpace.fromJson(item, language: language);
        if (parsed != null && (parsed.id == 0 || seenIds.add(parsed.id))) {
          spaces.add(parsed);
        }
      }

      final meta = response['meta'];
      if (meta is Map && meta['last_page'] is num) {
        lastPage = (meta['last_page'] as num).toInt();
      } else {
        break;
      }
      page++;
    }

    return spaces;
  }

  Future<List<TourSpace>> getProjectTickets(
    String projectId,
    String language,
  ) async {
    final api = _api;
    if (api == null) throw EndPoints.projectTickets.unavailable;

    final response = await api.post(
      EndPoints.projectTicketsUrl,
      queryParameters: {'project_uuid': projectId},
    );
    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }

    final data = response['data'];
    if (data is! List) throw const FetchDataException();

    final spaces = <String, Map<String, dynamic>>{};
    final tickets = <String, List<Map>>{};
    for (final ticket in data.whereType<Map>()) {
      final rawSpace = ticket['project_space'];
      final space = rawSpace is Map ? rawSpace : const {};
      final spaceId = ticket['project_space_id'] ?? space['id'];
      final key = spaceId?.toString() ?? '';
      spaces.putIfAbsent(
        key,
        () => {
          'id': spaceId,
          'project_id': space['project_id'] ?? ticket['project_id'],
          'space_name': space['space_name'] ?? (spaceId == null ? '—' : null),
          'floor_name': space['floor_name'],
          'building_name': space['building_name'],
          'space_area': space['space_area'],
          'ceiling_height': space['ceiling_height'],
        },
      );
      (tickets[key] ??= []).add(ticket);
    }

    return [
      for (final entry in spaces.entries)
        ?TourSpace.fromJson({
          ...entry.value,
          'tickets': tickets[entry.key],
        }, language: language),
    ];
  }

  Future<Inspection> getInspection(String projectId, String language) async {
    final detailsFuture = _getProjectDetails(projectId);
    final ticketsFuture = getProjectTickets(projectId, language)
        .then<List<TourSpace>?>(
          (value) => value,
          onError: (Object error, StackTrace stackTrace) {
            if (error is ServerException) return null;
            Error.throwWithStackTrace(error, stackTrace);
          },
        );
    ticketsFuture.ignore();
    final spacesFuture = getProjectSpaces(projectId, language).then(
      (value) => value,
      onError: (Object error, StackTrace stackTrace) {
        if (error is ServerException) return const <TourSpace>[];
        Error.throwWithStackTrace(error, stackTrace);
      },
    );

    final Map<dynamic, dynamic> payload;
    try {
      payload = await detailsFuture;
    } catch (_) {
      spacesFuture.ignore();
      rethrow;
    }
    final bundle = InspectionSpacesBundle.fromSpaces(
      await spacesFuture,
      ticketSpaces: await ticketsFuture,
    );
    return _inspectionFromDetails(payload, language, bundle);
  }

  Future<Inspection> getInspectionOverview(
    String projectId,
    String language,
  ) async {
    if (!supportsDeferredProjectData) return getInspection(projectId, language);

    final payload = await _getProjectDetails(projectId);
    return _inspectionFromDetails(
      payload,
      language,
      const InspectionSpacesBundle(rooms: [], notes: []),
    );
  }

  Inspection _inspectionFromDetails(
    Map<dynamic, dynamic> payload,
    String language,
    InspectionSpacesBundle bundle,
  ) {
    final rawOverview = payload['project_overview_details'];
    if (rawOverview is! Map) throw const FetchDataException();

    final overviewMap = rawOverview is Map<String, dynamic>
        ? rawOverview
        : Map<String, dynamic>.from(rawOverview);

    final rawSummary = payload['summary_of_technical_notes'];
    final summary = rawSummary is Map
        ? TechnicalNotesSummary.fromJson(
            rawSummary is Map<String, dynamic>
                ? rawSummary
                : Map<String, dynamic>.from(rawSummary),
          )
        : null;

    final rawDetails = payload['technical_notes_details'];
    final details = rawDetails is Map
        ? TechnicalNotesDetails.fromJson(
            rawDetails is Map<String, dynamic>
                ? rawDetails
                : Map<String, dynamic>.from(rawDetails),
          )
        : null;

    final project = InspectionProject.fromOverviewDetailsJson(
      overviewMap,
      language: language,
      observationCount: summary?.totalObservations ?? bundle.notes.length,
    );

    return Inspection(
      rooms: bundle.rooms,
      notes: bundle.notes,
      project: project,
      summary: summary,
      technicalDetails: details,
    );
  }

  Future<Map<dynamic, dynamic>> _getProjectDetails(String projectId) async {
    final api = _api;
    if (api == null) throw EndPoints.inspection.unavailable;

    final response = await api.post(
      EndPoints.inspection.url,
      body: {'project_uuid': projectId},
    );
    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }
    return response['data'] is Map ? response['data'] as Map : response;
  }

  Future<PartialReportResponse> createPartialInspectionReport(
    String projectUuid,
    Set<int> ticketIds, {
    String language = 'ar',
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.createPartialInspectionReport.unavailable;

    final response = await api.post(
      EndPoints.createPartialInspectionReportUrl(projectUuid),
      body: {'ticket_ids': ticketIds.toList()},
    );
    if (response is Map && response['success'] == false) {
      throw FetchDataException(response['message']?.toString());
    }

    if (response is! Map) {
      return const PartialReportResponse();
    }

    final rawMessage = response['message']?.toString().trim();
    final message = (rawMessage != null && rawMessage.isNotEmpty)
        ? rawMessage
        : null;
    final hasFilesField = response.containsKey('files');
    final urls = _extractPartialReportFileUrls(response['files'], language);

    return PartialReportResponse(
      urls: urls,
      message: message,
      hasFilesField: hasFilesField,
    );
  }

  List<Uri> _extractPartialReportFileUrls(dynamic files, String language) {
    if (files is! Map) return const [];
    final keys = language == 'ar' ? ['ar', 'en'] : ['en', 'ar'];
    final candidates = <Uri>{};

    void addCandidate(dynamic value) {
      if (value is! String) return;
      final uri = Uri.tryParse(value.trim());
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty) {
        candidates.add(uri);
      }
    }

    for (final key in keys) {
      final entry = files[key];
      if (entry is List) {
        for (final item in entry) {
          addCandidate(item);
        }
      } else {
        addCandidate(entry);
      }
    }
    return candidates.toList();
  }

  Future<List<Uri>> getPartialInspectionReportUrls(
    String projectUuid,
    String language,
  ) async {
    final details = await _getProjectDetails(projectUuid);
    final technicalDetails = details['technical_notes_details'];
    final urls =
        details['partial_eba_report_url'] ??
        (technicalDetails is Map
            ? technicalDetails['partial_eba_report_url']
            : null);
    if (urls is! Map) return const [];
    final keys = language == 'ar' ? ['pdf_ar', 'pdf_en'] : ['pdf_en', 'pdf_ar'];
    final candidates = <Uri>{};
    for (final key in keys) {
      final path = urls[key];
      final uri = path is String ? Uri.tryParse(path.trim()) : null;
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty) {
        candidates.add(uri);
      }
    }
    return candidates.toList();
  }

  Future<List<String>> getNotifications(String language) async =>
      throw EndPoints.notifications.unavailable;

  Future<Uri?> getShareLink(String projectId) async =>
      throw EndPoints.shareLink.unavailable;

  Future<List<Observation>> getReportArchive(
    String projectId,
    ReportVersion version,
    String language, {
    required bool confirmation,
  }) async => throw EndPoints.reportArchive.unavailable;
}

class PartialReportResponse {
  const PartialReportResponse({
    this.urls = const [],
    this.message,
    this.hasFilesField = false,
  });

  final List<Uri> urls;
  final String? message;
  final bool hasFilesField;
}
