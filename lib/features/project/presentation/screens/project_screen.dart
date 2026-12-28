import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/request_content_state.dart';
import '../../../../config/themes/theme_helper.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import '../widgets/project_app_bar.dart';
import '../widgets/project_overview.dart';
import '../widgets/inspection_loading.dart';
import '../widgets/notes_view.dart';
import '../widgets/spatial_view.dart';
import '../widgets/tour_view.dart';
import '../widgets/partial_report_button.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({this.initialTab = ProjectTab.overview, super.key});

  final ProjectTab initialTab;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    final project = cubit.project;
    final colors = ThemeHelper.colorsOf(context);
    final titleColor = Theme.of(context).brightness == Brightness.dark
        ? colors.textPrimary
        : AppColors.primary49;
    return BlocConsumer<ProjectCubit, ProjectState>(
      listener: (context, state) {},
      builder: (context, state) {
        final data = state.inspection;
        final activeProject = data?.project ?? project;
        return PopScope(
          canPop: state.tab == ProjectTab.overview,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && cubit.state.tab != ProjectTab.overview) {
              cubit.tab(ProjectTab.overview);
            }
          },
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: ProjectAppBar(project: activeProject),
            body: SafeArea(
              bottom: false,
              child: state is ProjectError
                  ? RequestContentState.error(
                      onRetry: () => cubit.load(
                        context.locale.languageCode,
                        initialTab: initialTab,
                      ),
                    )
                  : state is ProjectTabError
                  ? RequestContentState.error(
                      onRetry: () => cubit.tab(state.tab),
                    )
                  : state is ProjectTourEmpty
                  ? RequestContentState.empty(onRetry: cubit.retryTour)
                  : state is ProjectLoading ||
                        state is ProjectTabLoading ||
                        state is ProjectInitial ||
                        data == null
                  ? const InspectionLoading()
                  : switch (state.tab) {
                      ProjectTab.overview => ProjectOverview(
                        project: activeProject,
                        data: data,
                      ),
                      ProjectTab.notes => NotesViewPanel(data: data),
                      ProjectTab.tour =>
                        data.hasProjectSpaces
                            ? TourView(state: state)
                            : SpatialView(state: state),
                      ProjectTab.plan => SpatialView(state: state),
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
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                            child: Material(
                              color: AppColors.primary49,
                              elevation: 6,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  spacing: 8,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'selected'.tr(
                                          args: ['${selected.length}'],
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: context
                                          .read<NotesCubit>()
                                          .clear,
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: .14),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      child: Text('cancel'.tr()),
                                    ),
                                    PartialReportButton(selected: selected),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                Divider(height: 1, color: colors.borderColor),
                NavigationBar(
                  height: 62,
                  backgroundColor: colors.surface,
                  indicatorColor: Colors.transparent,
                  labelTextStyle: WidgetStateProperty.resolveWith(
                    (states) => TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: states.contains(WidgetState.disabled)
                          ? colors.textSecondary.withValues(alpha: .35)
                          : states.contains(WidgetState.selected)
                          ? titleColor
                          : colors.textSecondary,
                    ),
                  ),
                  selectedIndex: state.tab.index,
                  onDestinationSelected: (i) => cubit.tab(ProjectTab.values[i]),
                  destinations: [
                    for (final tab in ProjectTab.values)
                      NavigationDestination(
                        enabled: state.isTabEnabled(tab),
                        icon: Icon(
                          const [
                            Icons.home_outlined,
                            Icons.format_list_bulleted,
                            Icons.vrpano_outlined,
                            Icons.dashboard_outlined,
                          ][tab.index],
                          size: 22,
                          color: !state.isTabEnabled(tab)
                              ? colors.textSecondary.withValues(alpha: .35)
                              : state.tab == tab
                              ? colors.secondary
                              : colors.textSecondary,
                        ),
                        label: tab.name.tr(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
