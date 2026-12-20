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

class ReportVersion {
  const ReportVersion(this.version, this.date, this.pages);
  final String version;
  final DateTime date;
  final int pages;
}

class InspectionProject {
  const InspectionProject({
    required this.id,
    required this.name,
    required this.location,
    required this.propertyType,
    required this.package,
    required this.status,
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
  final String? image,
      inspector,
      confirmationInspector,
      area,
      land,
      age,
      deed,
      address,
      coordinates;
  final Uri? shareLink;
  final InspectionStatus status;
  final DateTime? inspectionDate;
  final int observationCount;
  final ReportVersion? inspectionReport, confirmationReport;
  int get reportCount => [inspectionReport, confirmationReport].nonNulls.length;
}

class Portfolio {
  const Portfolio({
    required this.name,
    required this.phone,
    required this.projects,
  });
  final String name, phone;
  final List<InspectionProject> projects;
  int get reportCount => projects.fold(0, (count, p) => count + p.reportCount);
  int get observationCount =>
      projects.fold(0, (count, p) => count + p.observationCount);
}
