import '../../../core/api/end_points.dart';
import '../../project/data/model/inspection.dart';
import 'model/inspection_project.dart';

class MainRepo {
  Future<Portfolio> getProjects(String language) async =>
      throw EndPoints.projects.unavailable;
  Future<Inspection> getInspection(String projectId, String language) async =>
      throw EndPoints.inspection.unavailable;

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
