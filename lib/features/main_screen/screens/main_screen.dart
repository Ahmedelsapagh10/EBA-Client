import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/themes/theme_cubit.dart';
import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/assets_manager.dart';
import '../../../core/utils/restart_app_class.dart';
import '../cubit/main_cubit.dart';
import '../data/model/inspection_project.dart';
import '../widget/inspection_project_card.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  InspectionStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        title: Image.asset(
          Theme.of(context).brightness == Brightness.dark
              ? ImageAssets.wordmarkWhite
              : ImageAssets.wordmark,
          width: 112,
          semanticLabel: 'CPV ARABIA · EBA',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final language = context.locale.languageCode == 'ar'
                  ? 'en'
                  : 'ar';
              await context.setLocale(Locale(language, ''));
              if (context.mounted) {
                HotRestartController.performHotRestart(context);
              }
            },
            child: Text(
              context.locale.languageCode == 'ar' ? 'EN' : 'عربي',
              style: TextStyle(color: colors.textPrimary),
            ),
          ),
          IconButton(
            tooltip: 'change_theme'.tr(),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(context),
          ),
        ],
      ),
      body: BlocBuilder<MainCubit, List<InspectionProject>>(
        builder: (context, projects) {
          final visibleProjects = projects
              .where(
                (project) =>
                    _selectedStatus == null ||
                    project.status == _selectedStatus,
              )
              .toList();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                    child: Text(
                      'inspection_projects'.tr(),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'inspection_sample_data'.tr(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        for (final status in [null, ...InspectionStatus.values])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              label: Text(
                                (status?.translationKey ?? 'all').tr(),
                              ),
                              selected: _selectedStatus == status,
                              selectedColor: colors.fixedPrimary,
                              labelStyle: TextStyle(
                                color: _selectedStatus == status
                                    ? Colors.white
                                    : colors.textPrimary,
                              ),
                              showCheckmark: false,
                              onSelected: (selected) => setState(
                                () =>
                                    _selectedStatus = selected ? status : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: visibleProjects.isEmpty
                        ? Center(child: Text('inspection_no_projects'.tr()))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: visibleProjects.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) =>
                                InspectionProjectCard(
                                  project: visibleProjects[index],
                                ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
