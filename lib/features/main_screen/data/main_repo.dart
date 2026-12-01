import '../../../core/utils/assets_manager.dart';
import 'model/inspection_project.dart';

class MainRepo {
  const MainRepo();

  List<InspectionProject> getProjects() => const [
    InspectionProject(
      id: 'P-1042',
      image: ImageAssets.onboardingImage1,
      status: InspectionStatus.confirmationApproved,
      inspectionDate: '2026-09-14',
      observationCount: 38,
      inspectionReport: 'v02',
      confirmationReport: 'v01',
    ),
    InspectionProject(
      id: 'P-1057',
      image: ImageAssets.onboardingImage2,
      status: InspectionStatus.confirmationScheduled,
      inspectionDate: '2026-10-30',
      observationCount: 52,
      inspectionReport: 'v01',
    ),
    InspectionProject(
      id: 'P-1088',
      image: ImageAssets.onboardingImage3,
      status: InspectionStatus.inspectionApproved,
      inspectionDate: '2026-11-09',
      observationCount: 19,
      inspectionReport: 'v00',
    ),
    InspectionProject(
      id: 'P-1101',
      image: 'assets/images/hittin_villa.jpg',
      status: InspectionStatus.scheduled,
      inspectionDate: '2026-11-24',
      observationCount: 0,
    ),
  ];
}
