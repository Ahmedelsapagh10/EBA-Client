import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../cubit/project_cubit.dart';

class ProjectAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProjectAppBar({required this.project, super.key});

  final InspectionProject project;

  bool get _requested => project.status == InspectionStatus.requested;

  @override
  Size get preferredSize => Size.fromHeight(_requested ? 60 : kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    final requested = _requested;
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
                requested ? Icons.ios_share_outlined : Icons.share_outlined,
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
    );
  }
}
