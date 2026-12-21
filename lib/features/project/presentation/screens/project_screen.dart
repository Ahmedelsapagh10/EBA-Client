import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../config/themes/theme_helper.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import '../widgets/project_app_bar.dart';
import '../widgets/project_overview.dart';
import '../widgets/requested_project_overview.dart';
import '../widgets/notes_view.dart';
import '../widgets/spatial_view.dart';
import 'report_screen.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    final project = cubit.project;
    final requested = project.status == InspectionStatus.requested;
    final colors = ThemeHelper.colorsOf(context);
    final titleColor = Theme.of(context).brightness == Brightness.dark
        ? colors.textPrimary
        : AppColors.primary49;
    return BlocBuilder<ProjectCubit, ProjectState>(
      builder: (context, state) {
        final data = state.inspection;
        final requestOverview =
            requested &&
            project.reportCount == 0 &&
            data?.notes.isEmpty == true;
        return Scaffold(
          backgroundColor: requested ? colors.background : null,
          appBar: ProjectAppBar(project: project),
          body: SafeArea(
            bottom: false,
            child: state.failed
                ? Center(
                    child: TextButton(
                      onPressed: () => cubit.load(context.locale.languageCode),
                      child: Text(
                        '${'service_unavailable'.tr()} · ${'retry'.tr()}',
                      ),
                    ),
                  )
                : data == null
                ? const Center(child: CircularProgressIndicator())
                : switch (state.tab) {
                    ProjectTab.overview when requestOverview =>
                      RequestedProjectOverview(project: project, data: data),
                    ProjectTab.overview => ProjectOverview(
                      project: project,
                      data: data,
                    ),
                    ProjectTab.notes => NotesViewPanel(data: data),
                    ProjectTab.plan ||
                    ProjectTab.tour => SpatialView(state: state),
                  },
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (data != null)
                BlocSelector<NotesCubit, NotesState, Set<String>>(
                  selector: (s) => s.selected,
                  builder: (context, selected) => selected.isEmpty
                      ? const SizedBox.shrink()
                      : Material(
                          color: AppColors.primary49,
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'clear'.tr(),
                                onPressed: context.read<NotesCubit>().clear,
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'selected'.tr(args: ['${selected.length}']),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => openReport(
                                  context,
                                  data,
                                  ReportType.selected,
                                ),
                                icon: const Icon(Icons.description_outlined),
                                label: Text('selected_report'.tr()),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              if (requested) Divider(height: 1, color: colors.borderColor),
              NavigationBar(
                height: requested ? 62 : null,
                backgroundColor: requested ? colors.surface : null,
                indicatorColor: requested ? Colors.transparent : null,
                labelTextStyle: requested
                    ? WidgetStateProperty.resolveWith(
                        (states) => TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: states.contains(WidgetState.selected)
                              ? titleColor
                              : colors.textSecondary,
                        ),
                      )
                    : null,
                selectedIndex: state.tab.index,
                onDestinationSelected: (i) => cubit.tab(ProjectTab.values[i]),
                destinations: [
                  for (final tab in ProjectTab.values)
                    NavigationDestination(
                      enabled: tab == ProjectTab.overview || state.available,
                      icon: Icon(
                        (requested
                            ? const [
                                Icons.home_outlined,
                                Icons.format_list_bulleted,
                                Icons.language,
                                Icons.dashboard_outlined,
                              ]
                            : const [
                                Icons.home_outlined,
                                Icons.fact_check_outlined,
                                Icons.view_in_ar_outlined,
                                Icons.map_outlined,
                              ])[tab.index],
                        size: requested ? 22 : null,
                        color: requested
                            ? state.tab == tab
                                  ? colors.secondary
                                  : colors.textSecondary
                            : null,
                      ),
                      label: tab.name.tr(),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
