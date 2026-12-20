import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/project_overview.dart';
import '../widgets/notes_view.dart';
import '../widgets/spatial_view.dart';
import 'report_screen.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    final project = cubit.project;
    return BlocBuilder<ProjectCubit, ProjectState>(
      builder: (context, state) {
        final data = state.inspection;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary49,
            foregroundColor: Colors.white,
            title: Text(project.name),
            actions: [
              Builder(
                builder: (button) => IconButton(
                  tooltip: 'share'.tr(),
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () async {
                    if (cubit.sharing) return;
                    final link = await cubit.shareLink();
                    if (!button.mounted ||
                        ModalRoute.of(button)?.isCurrent != true) {
                      return;
                    }
                    final messenger = ScaffoldMessenger.of(button);
                    if (link == null) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('no_link'.tr())),
                      );
                      return;
                    }
                    try {
                      final box = button.findRenderObject() as RenderBox;
                      await SharePlus.instance.share(
                        ShareParams(
                          uri: link,
                          sharePositionOrigin:
                              box.localToGlobal(Offset.zero) & box.size,
                        ),
                      );
                    } on Exception {
                      if (context.mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text('action_error'.tr())),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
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
              NavigationBar(
                selectedIndex: state.tab.index,
                onDestinationSelected: (i) => cubit.tab(ProjectTab.values[i]),
                destinations: [
                  for (final tab in ProjectTab.values)
                    NavigationDestination(
                      enabled: tab == ProjectTab.overview || state.available,
                      icon: Icon(
                        const [
                          Icons.home_outlined,
                          Icons.fact_check_outlined,
                          Icons.view_in_ar_outlined,
                          Icons.map_outlined,
                        ][tab.index],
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
