import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/loading_shimmer.dart';
import '../../../core/widgets/request_content_state.dart';
import '../cubit/main_state.dart';
import '../data/model/inspection_project.dart';
import 'inspection_project_card.dart';

class ProjectList extends StatelessWidget {
  const ProjectList({
    required this.projects,
    required this.state,
    required this.onOpen,
    required this.onRetry,
    required this.onRefresh,
    super.key,
  });

  final List<InspectionProject> projects;
  final MainState state;
  final ValueChanged<InspectionProject> onOpen;
  final Future<void> Function() onRetry;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final current = state;
    final portfolio = current.portfolio!;
    final pageStatus = current is MainLoaded ? current.pageStatus : null;

    return SliverMainAxisGroup(
      slivers: [
        if (projects.isEmpty &&
            portfolio.nextPage == null &&
            current is MainLoaded)
          SliverFillRemaining(
            hasScrollBody: false,
            child: RequestContentState.empty(
              messageKey:
                  portfolio.projects.isEmpty && !current.hasActiveFilters
                  ? 'no_projects'
                  : 'inspection_no_projects',
              onRetry: onRefresh,
            ),
          ),
        SliverList.builder(
          itemCount: projects.length,
          itemBuilder: (_, index) {
            final project = projects[index];
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: InspectionProjectCard(
                key: ValueKey(project.id),
                project: project,
                onOpen: () => onOpen(project),
              ),
            );
          },
        ),
        if (pageStatus == ProjectsPageStatus.loading ||
            pageStatus == ProjectsPageStatus.failed)
          SliverToBoxAdapter(
            child: Center(
              child: pageStatus == ProjectsPageStatus.failed
                  ? RequestContentState.error(onRetry: onRetry)
                  : Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 24),
                      child: Semantics(
                        label: 'loading'.tr(),
                        child: const LoadingShimmerBlock(width: 64, height: 5),
                      ),
                    ),
            ),
          ),
      ],
    );
  }
}
