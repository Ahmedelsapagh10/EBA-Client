import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../cubit/project_cubit.dart';

class ProjectAppBar extends StatefulWidget implements PreferredSizeWidget {
  const ProjectAppBar({required this.project, super.key});

  final InspectionProject project;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  State<ProjectAppBar> createState() => _ProjectAppBarState();
}

class _ProjectAppBarState extends State<ProjectAppBar> {
  bool _loadingLink = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    final project = widget.project;
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? colors.textPrimary : AppColors.primary49;
    final outlinedIcon = IconButton.styleFrom(
      foregroundColor: titleColor,
      side: BorderSide(color: colors.borderColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return AppBar(
      backgroundColor: colors.surface,
      foregroundColor: titleColor,
      systemOverlayStyle: !dark
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      toolbarHeight: 60,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 14,
      shape: Border(bottom: BorderSide(color: colors.borderColor)),
      title: Row(
        spacing: 10,
        children: [
          IconButton.outlined(
            style: outlinedIcon,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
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
                  '${project.id} · ${[project.currentStep?.title, project.currentStep?.statusLabel].whereType<String>().where((s) => s.isNotEmpty).join(' · ').isNotEmpty ? [project.currentStep?.title, project.currentStep?.statusLabel].whereType<String>().where((s) => s.isNotEmpty).join(' · ') : project.status.translationKey.tr()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
      ),
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 14),
          child: Builder(
            builder: (button) => IconButton(
              tooltip: 'share'.tr(),
              style: outlinedIcon,
              icon: _loadingLink
                  ? const LoadingShimmerBlock(width: 18, height: 18, radius: 4)
                  : const Icon(Icons.ios_share_outlined, size: 18),
              onPressed: _loadingLink
                  ? null
                  : () async {
                      if (cubit.sharing) return;
                      setState(() => _loadingLink = true);
                      final link = await cubit.shareLink().whenComplete(() {
                        if (mounted) setState(() => _loadingLink = false);
                      });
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
    );
  }
}
