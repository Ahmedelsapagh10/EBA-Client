import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../config/themes/theme_helper.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../cubit/project_cubit.dart';
import '../../cubit/notes_cubit.dart';
import 'package:share_plus/share_plus.dart';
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? colors.textPrimary : AppColors.primary49;
    final outlinedIcon = IconButton.styleFrom(
      foregroundColor: titleColor,
      side: BorderSide(color: colors.borderColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return BlocBuilder<ProjectCubit, ProjectState>(
      builder: (context, state) {
        final data = state.inspection;
        final requestOverview =
            requested &&
            project.reportCount == 0 &&
            data?.notes.isEmpty == true;
        return Scaffold(
          backgroundColor: requested ? colors.background : null,
          appBar: AppBar(
            backgroundColor: requested ? colors.surface : AppColors.primary49,
            foregroundColor: requested ? titleColor : Colors.white,
            systemOverlayStyle: requested && !dark
                ? SystemUiOverlayStyle.dark
                : SystemUiOverlayStyle.light,
            toolbarHeight: requested ? 60 : null,
            scrolledUnderElevation: requested ? 0 : null,
            automaticallyImplyLeading: !requested,
            titleSpacing: requested ? 14 : null,
            shape: requested
                ? Border(bottom: BorderSide(color: colors.borderColor))
                : null,
            title: requested
                ? Row(
                    spacing: 10,
                    children: [
                      IconButton.outlined(
                        style: outlinedIcon,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(Icons.chevron_left, size: 20),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: titleColor,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${project.id} · ${project.status.translationKey.tr()}',
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Text(project.name),
            actions: [
              Padding(
                padding: EdgeInsetsDirectional.only(end: requested ? 14 : 0),
                child: Builder(
                  builder: (button) => IconButton(
                    tooltip: 'share'.tr(),
                    style: requested ? outlinedIcon : null,
                    icon: Icon(
                      requested
                          ? Icons.ios_share_outlined
                          : Icons.share_outlined,
                      size: requested ? 18 : null,
                    ),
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
