import 'package:easy_localization/easy_localization.dart';

enum ProjectStageKey {
  inspectionRequest('inspection_request'),
  inspectionVisit('inspection_visit'),
  inspectionReport('inspection_report'),
  confirmationVisit('confirmation_visit'),
  confirmationReport('confirmation_report'),
  closed('closed');

  const ProjectStageKey(this.apiKey);

  final String apiKey;

  String get translationKey => 'project_stage_$apiKey';

  static ProjectStageKey? tryParse(String? raw) {
    final normalized = raw?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    for (final value in values) {
      if (value.apiKey == normalized) return value;
    }
    return null;
  }
}

enum ProjectStepStatus {
  completed('completed'),
  inProgress('in_progress'),
  pending('pending');

  const ProjectStepStatus(this.apiKey);

  final String apiKey;

  String get translationKey => 'project_step_status_$apiKey';

  static ProjectStepStatus? tryParse(String? raw) {
    final normalized = raw?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    for (final value in values) {
      if (value.apiKey == normalized) return value;
    }
    return null;
  }
}

enum InspectionStatus {
  requested,
  scheduled,
  inspectionApproved,
  confirmationScheduled,
  confirmationApproved,
  unknown;

  String get translationKey => 'inspection_status_$name';
  int get progress => switch (this) {
    requested => 1,
    scheduled => 1,
    inspectionApproved => 3,
    confirmationScheduled => 4,
    confirmationApproved => 6,
    unknown => 0,
  };
}

class PortfolioStats {
  const PortfolioStats({
    this.projectsCount = 0,
    this.approvedReportsCount = 0,
    this.ticketsCount = 0,
    this.visitsCount = 0,
  });

  final int projectsCount;
  final int approvedReportsCount;
  final int ticketsCount;
  final int visitsCount;

  factory PortfolioStats.fromJson(Map<String, dynamic> json) => PortfolioStats(
    projectsCount: _parseInt(json['projects_count']) ?? 0,
    approvedReportsCount: _parseInt(json['total_reports_approved_count']) ?? 0,
    ticketsCount: _parseInt(json['total_tickets_count']) ?? 0,
    visitsCount: _parseInt(json['total_visits_count']) ?? 0,
  );
}

class ProjectStep {
  const ProjectStep({
    required this.key,
    required this.title,
    required this.order,
    required this.status,
    required this.statusLabel,
  });

  final String key;
  final String title;
  final int order;
  final String status;
  final String statusLabel;

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'in_progress';
  bool get isPending => status == 'pending';

  ProjectStageKey? get stageKey => ProjectStageKey.tryParse(key);
  ProjectStepStatus? get stepStatus => ProjectStepStatus.tryParse(status);

  factory ProjectStep.fromJson(Map<String, dynamic> json) => ProjectStep(
    key: _cleanText(json['key']) ?? '',
    title: _cleanText(json['title']) ?? '',
    order: _parseInt(json['order']) ?? 0,
    status: _cleanText(json['status']) ?? '',
    statusLabel: _cleanText(json['status_label']) ?? '',
  );
}

class ReportVersion {
  const ReportVersion(this.version, this.date, this.pages, {this.dateLabel});

  final String version;
  final DateTime? date;
  final int? pages;
  final String? dateLabel;

  String formattedDate(DateFormat formatter) {
    final parsed = date;
    if (parsed != null) return formatter.format(parsed);
    return dateLabel ?? '';
  }

  static ReportVersion? fromRevisionJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final revision = _cleanText(json['revision']);
    final rawDate = _cleanText(json['technical_manager_approved_date']);
    if (revision == null || rawDate == null) return null;
    final parsedDate = DateTime.tryParse(rawDate);
    return ReportVersion(
      revision,
      parsedDate,
      null,
      dateLabel: parsedDate == null ? rawDate : null,
    );
  }
}

class InspectionProject {
  const InspectionProject({
    required this.id,
    required this.name,
    required this.location,
    required this.propertyType,
    required this.package,
    required this.status,
    this.uuid,
    this.number,
    this.districtName,
    this.currentStep,
    this.steps = const [],
    this.image,
    this.inspectionDate,
    this.observationCount = 0,
    this.inspectionReport,
    this.confirmationReport,
    this.inspector,
    this.confirmationInspector,
    this.area,
    this.land,
    this.age,
    this.deed,
    this.address,
    this.coordinates,
    this.shareLink,
  });

  final String id, name, location, propertyType, package;
  final String? uuid,
      districtName,
      image,
      inspector,
      confirmationInspector,
      area,
      land,
      age,
      deed,
      address,
      coordinates;
  final int? number;
  final ProjectStep? currentStep;
  final List<ProjectStep> steps;
  final Uri? shareLink;
  final InspectionStatus status;
  final DateTime? inspectionDate;
  final int observationCount;
  final ReportVersion? inspectionReport, confirmationReport;

  String get apiUuid => (uuid != null && uuid!.isNotEmpty) ? uuid! : id;

  int get reportCount => [inspectionReport, confirmationReport].nonNulls.length;

  ProjectStageKey? get currentStageKey =>
      currentStep?.stageKey ??
      switch (status) {
        InspectionStatus.requested => ProjectStageKey.inspectionRequest,
        InspectionStatus.scheduled => ProjectStageKey.inspectionVisit,
        InspectionStatus.inspectionApproved => ProjectStageKey.inspectionReport,
        InspectionStatus.confirmationScheduled =>
          ProjectStageKey.confirmationVisit,
        InspectionStatus.confirmationApproved =>
          ProjectStageKey.confirmationReport,
        InspectionStatus.unknown => null,
      };

  ProjectStepStatus? get currentStepStatus =>
      currentStep?.stepStatus ??
      switch (status) {
        InspectionStatus.requested => ProjectStepStatus.pending,
        InspectionStatus.scheduled => ProjectStepStatus.inProgress,
        InspectionStatus.inspectionApproved => ProjectStepStatus.completed,
        InspectionStatus.confirmationScheduled => ProjectStepStatus.inProgress,
        InspectionStatus.confirmationApproved => ProjectStepStatus.completed,
        InspectionStatus.unknown => null,
      };

  factory InspectionProject.fromJson(
    Map<String, dynamic> json, {
    String language = 'ar',
  }) {
    final number = _parseInt(json['id']);
    final uuid = _cleanText(json['uuid']);
    final displayId = number != null ? '#$number' : (uuid ?? '');
    final rawName = _cleanText(json['project_name']);
    final fallbackName = number != null
        ? (language == 'ar' ? 'مشروع #$number' : 'Project #$number')
        : '—';
    final address = _cleanText(json['address']);
    final districtName = _cleanText(json['district_name']);
    final inspectionReport = ReportVersion.fromRevisionJson(
      _asMap(json['report_project_revision']),
    );
    final confirmationReport = ReportVersion.fromRevisionJson(
      _asMap(json['confirmation_project_revision']),
    );
    final currentStepMap = _asMap(json['current_project_step']);
    final currentStep = currentStepMap == null
        ? null
        : ProjectStep.fromJson(currentStepMap);
    final rawSteps = json['project_steps'];
    final steps = rawSteps is List
        ? rawSteps
              .map(_asMap)
              .whereType<Map<String, dynamic>>()
              .map(ProjectStep.fromJson)
              .toList()
        : <ProjectStep>[];
    steps.sort((a, b) => a.order.compareTo(b.order));

    return InspectionProject(
      id: displayId,
      uuid: uuid,
      number: number,
      name: rawName ?? fallbackName,
      location: address ?? districtName ?? '',
      districtName: districtName,
      address: address,
      propertyType: '',
      package: _cleanText(json['package_name']) ?? '',
      image: _cleanText(json['building_image']),
      observationCount: _parseInt(json['tickets_count']) ?? 0,
      inspectionReport: inspectionReport,
      confirmationReport: confirmationReport,
      currentStep: currentStep,
      steps: steps,
      status: _resolveStatus(
        currentStep: currentStep,
        steps: steps,
        inspectionReport: inspectionReport,
        confirmationReport: confirmationReport,
      ),
    );
  }
}

class Portfolio {
  const Portfolio({
    required this.name,
    required this.phone,
    required this.projects,
    this.stats,
  });

  final String name, phone;
  final List<InspectionProject> projects;
  final PortfolioStats? stats;

  int get projectCount => stats?.projectsCount ?? projects.length;
  int get reportCount =>
      stats?.approvedReportsCount ??
      projects.fold(0, (count, p) => count + p.reportCount);
  int get observationCount =>
      stats?.ticketsCount ??
      projects.fold(0, (count, p) => count + p.observationCount);
  int get visitsCount => stats?.visitsCount ?? 0;
}

InspectionStatus _resolveStatus({
  required ProjectStep? currentStep,
  required List<ProjectStep> steps,
  required ReportVersion? inspectionReport,
  required ReportVersion? confirmationReport,
}) {
  return switch (currentStep?.key) {
    'inspection_request' => InspectionStatus.requested,
    'inspection_visit' =>
      currentStep!.status == 'pending'
          ? InspectionStatus.requested
          : InspectionStatus.scheduled,
    'inspection_report' =>
      currentStep!.isCompleted || inspectionReport != null
          ? InspectionStatus.inspectionApproved
          : InspectionStatus.scheduled,
    'confirmation_visit' => InspectionStatus.confirmationScheduled,
    'confirmation_report' =>
      currentStep!.isCompleted || confirmationReport != null
          ? InspectionStatus.confirmationApproved
          : InspectionStatus.confirmationScheduled,
    'closed' =>
      confirmationReport != null ||
              steps.any((s) => s.key == 'confirmation_report' && s.isCompleted)
          ? InspectionStatus.confirmationApproved
          : InspectionStatus.inspectionApproved,
    _ => InspectionStatus.unknown,
  };
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? _cleanText(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}
