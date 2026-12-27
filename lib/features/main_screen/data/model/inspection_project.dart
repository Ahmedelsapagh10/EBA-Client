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
  const ReportVersion(
    this.version,
    this.date,
    this.pages, {
    this.dateLabel,
    this.reportUrl,
  });

  final String version;
  final DateTime? date;
  final int? pages;
  final String? dateLabel;
  final String? reportUrl;

  String formattedDate(DateFormat formatter) {
    final parsed = date;
    if (parsed != null) return formatter.format(parsed);
    return dateLabel ?? '';
  }

  static ReportVersion? fromRevisionJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final revision = _cleanText(json['revision']);
    final rawDate = _cleanText(json['technical_manager_approved_date']);
    final reportUrl =
        _parseHttpUrl(json['eba_report_url']) ??
        _parseHttpUrl(json['confirmation_report_url']);
    if (revision == null || (rawDate == null && reportUrl == null)) return null;
    final parsedDate = rawDate == null ? null : DateTime.tryParse(rawDate);
    return ReportVersion(
      revision,
      parsedDate,
      null,
      dateLabel: parsedDate == null ? rawDate : null,
      reportUrl: reportUrl,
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
    this.clientName,
    this.inspectionDateLabel,
    this.buildings,
    this.totalFloors,
    this.totalSpaces,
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
      coordinates,
      clientName,
      inspectionDateLabel,
      buildings;
  final int? number, totalFloors, totalSpaces;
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
      image: _parseHttpUrl(json['building_image']),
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

  factory InspectionProject.fromOverviewDetailsJson(
    Map<String, dynamic> json, {
    String language = 'ar',
    int? observationCount,
  }) {
    final number = _parseInt(json['id']);
    final uuid = _cleanText(json['uuid']);
    final displayId = number != null ? '#$number' : (uuid ?? '');
    final rawName = _cleanText(json['project_name']);
    final fallbackName = number != null
        ? (language == 'ar' ? 'مشروع #$number' : 'Project #$number')
        : '—';
    final locationMap = _asMap(json['location']);
    final address =
        _cleanText(locationMap?['address']) ?? _cleanText(json['address']);
    final coordinates = _parseCoordinates(locationMap?['coordinates']);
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

    final rawVisitDate = _cleanText(json['inspection_visit_date']);
    final parsedVisitDate = rawVisitDate == null
        ? null
        : DateTime.tryParse(rawVisitDate);

    return InspectionProject(
      id: displayId,
      uuid: uuid,
      number: number,
      name: rawName ?? fallbackName,
      location: address ?? districtName ?? '',
      districtName: districtName,
      address: address ?? districtName,
      coordinates: coordinates,
      propertyType:
          _cleanText(json['building_type_with_floors_and_annexes']) ?? '',
      package: _cleanText(json['package_name']) ?? '',
      image: _parseHttpUrl(json['building_image']),
      observationCount:
          observationCount ?? _parseInt(json['tickets_count']) ?? 0,
      inspectionReport: inspectionReport,
      confirmationReport: confirmationReport,
      currentStep: currentStep,
      steps: steps,
      clientName: _cleanText(json['client_name']),
      area: _formatArea(json['built_up_area']),
      age: _cleanText(json['occupancy_year']),
      inspectionDate: parsedVisitDate,
      inspectionDateLabel: parsedVisitDate == null ? rawVisitDate : null,
      inspector: _cleanText(json['inspector_name_for_inspection_visit']),
      confirmationInspector: _cleanText(
        json['inspector_name_for_confirmation_visit'],
      ),
      buildings: _formatBuildings(json['buildings']),
      totalFloors: _parseInt(json['total_floors']),
      totalSpaces: _parseInt(json['total_spaces']),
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
    this.nextPage,
    this.resultCount,
  });

  final String name, phone;
  final List<InspectionProject> projects;
  final PortfolioStats? stats;
  final int? nextPage, resultCount;

  InspectionProject? projectByReference(String reference) => projects
      .where(
        (project) =>
            project.id == reference ||
            project.apiUuid == reference ||
            project.number?.toString() == reference,
      )
      .firstOrNull;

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

String? _parseHttpUrl(dynamic value) {
  final text = _cleanText(value);
  if (text == null) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
    return null;
  }
  return uri.host.isEmpty ? null : text;
}

String? _formatArea(dynamic value) {
  final raw = _cleanText(value);
  if (raw == null) return null;
  final parsed = double.tryParse(raw);
  if (parsed == null) return raw;
  if (parsed <= 0) return null;
  final formatted = parsed == parsed.roundToDouble()
      ? parsed.round().toString()
      : parsed.toStringAsFixed(2);
  return '$formatted m²';
}

String? _formatBuildings(dynamic value) {
  final raw = _cleanText(value);
  if (raw == null) return null;
  final parts = raw
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return null;
  return parts.join('، ');
}

String? _parseCoordinates(dynamic value) {
  final direct = _cleanText(value);
  if (direct != null && value is! Map) return direct;
  final map = _asMap(value);
  if (map == null) return null;
  final lat = _cleanText(map['lat'] ?? map['latitude']);
  final lng = _cleanText(map['lng'] ?? map['lon'] ?? map['longitude']);
  if (lat == null || lng == null) return null;
  return '$lat, $lng';
}
