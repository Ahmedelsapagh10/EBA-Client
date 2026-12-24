import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/inspection_request/data/request_repo.dart';
import 'package:eba_client/features/inspection_request/data/model/inspection_order.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';
import 'package:eba_client/core/error/exceptions.dart';

import 'inspection_data.dart';

class LocalPortfolio extends MainRepo {
  @override
  Future<List<String>> getNotifications(String language) async =>
      notifications(language);

  @override
  Future<Uri?> getShareLink(String projectId) async => null;

  final orders = <InspectionProject>[];
  @override
  Future<Portfolio> getProjects(String language, {String? search}) async =>
      Portfolio(
        name: clientName(language),
        phone: clientPhone,
        projects: [...orders, ...properties(language)],
      );
  @override
  Future<Inspection> getInspection(String projectId, String language) async {
    if (orders.any((item) => item.id == projectId)) {
      return Inspection(rooms: const [], notes: const []);
    }
    return inspectionFor(projectId, language);
  }

  @override
  Future<List<Observation>> getReportArchive(
    String projectId,
    ReportVersion version,
    String language, {
    required bool confirmation,
  }) async {
    final project = properties(
      language,
    ).where((p) => p.id == projectId).firstOrNull;
    final report = confirmation
        ? project?.confirmationReport
        : project?.inspectionReport;
    if (report == null ||
        report.version != version.version ||
        report.date != version.date) {
      throw const NotFoundException();
    }
    final data = inspectionFor(projectId, language);
    final archive = confirmation
        ? data.confirmationArchive
        : data.inspectionArchive;
    if (archive == null) throw const NotFoundException();
    return archive;
  }
}

class LocalRequests extends RequestRepo {
  LocalRequests(
    this.account, {
    this.paymentScenario = const String.fromEnvironment('EBA_PAYMENT_SCENARIO'),
  });
  final String paymentScenario;
  final LocalPortfolio account;
  @override
  Future<Catalog> catalog() async => localCatalog();

  @override
  Future<Quote> quote({
    required String package,
    required List<Service> services,
    required int? area,
    required Quote estimate,
  }) async => estimate;

  @override
  Future<OrderResult> paymentStatus(
    OrderResult previous,
    String language,
  ) async => previous;

  @override
  Future<OrderResult> submit(InspectionOrder order, String language) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final outcome = switch (paymentScenario) {
      'failed' => PaymentStatus.failed,
      'cancelled' => PaymentStatus.cancelled,
      'pending' => PaymentStatus.pending,
      _ => null,
    };
    if (outcome != null) return OrderResult(outcome);
    final ar = language == 'ar';
    final serial = account.orders.length + 1;
    final fields = order.fields;
    final city = fields['city']!;
    final project = InspectionProject(
      id: 'P-${1101 + serial * 7}',
      name: ar ? 'طلب فحص — $city' : 'Inspection — $city',
      location: city,
      propertyType:
          '${fields['purposeLabel']} · ${fields['floors']} ${ar ? 'طوابق' : 'floors'}',
      package: fields['packageLabel']!,
      status: InspectionStatus.requested,
      image: 'assets/images/requested_project_frame.jpg',
      area: order.largeArea ? '${fields['size']} m²' : '≤ 400 m²',
    );
    account.orders.insert(0, project);
    final sadad = order.payment == PaymentMethod.sadad;
    return OrderResult(
      sadad ? PaymentStatus.due : PaymentStatus.paid,
      project: project,
      reference: 'EBA-${100000 + serial}',
      paymentNumber: sadad ? '${100000000000 + serial}' : null,
      biller: sadad ? 'CPV Arabia' : null,
      billerCode: sadad ? '229' : null,
    );
  }
}
