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

  Future<Portfolio> getProjects(String language, {String? search}) async {
    final api = _api;
    if (api == null) throw EndPoints.projects.unavailable;

    final term = search?.trim() ?? '';
    final response = await api.get(
      EndPoints.projectsUrl,
      queryParameters: term.isEmpty ? null : {'search': term},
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
    if (rawProjects is! List) {
      throw const FetchDataException();
    }

    final projects = rawProjects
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
    );
  }

  Future<Inspection> getInspection(String projectId, String language) async {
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

    final payload = response['data'] is Map
        ? response['data'] as Map
        : response;
    final rawOverview = payload['project_overview_details'];
    if (rawOverview is! Map) {
      throw const FetchDataException();
    }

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
      observationCount: summary?.totalObservations,
    );

    return Inspection(
      rooms: const [],
      notes: const [],
      project: project,
      summary: summary,
      technicalDetails: details,
    );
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
