import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/main_repo.dart';
import '../data/model/inspection_project.dart';

class MainCubit extends Cubit<List<InspectionProject>> {
  MainCubit(MainRepo repository) : super(repository.getProjects());
}
