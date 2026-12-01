enum InspectionStatus {
  scheduled,
  inspectionApproved,
  confirmationScheduled,
  confirmationApproved;

  String get translationKey => 'inspection_status_$name';
}

class InspectionProject {
  const InspectionProject({
    required this.id,
    required this.image,
    required this.status,
    required this.inspectionDate,
    required this.observationCount,
    this.inspectionReport,
    this.confirmationReport,
  });

  final String id;
  final String image;
  final InspectionStatus status;
  final String inspectionDate;
  final int observationCount;
  final String? inspectionReport;
  final String? confirmationReport;

  String get translationPrefix => 'inspection_project_$id';
}
