import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../project/cubit/project_state.dart';
import '../../data/model/client_notification.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onToggleRead,
    super.key,
  });

  final ClientNotification notification;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final unread = !notification.isRead;
    final (icon, accent) = _appearance(notification.type);
    final date =
        notification.createdAtLabel ??
        DateFormat.yMMMd(
          context.locale.languageCode,
        ).format(notification.createdAt);
    final actionKey = _actionKey(notification);

    final background = unread
        ? Color.alphaBlend(
            AppColors.secondPrimary.withValues(alpha: dark ? .14 : .06),
            colors.surface,
          )
        : colors.surface;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: unread
              ? AppColors.secondPrimary.withValues(alpha: .45)
              : colors.borderColor,
          width: unread ? 1.2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: dark ? .22 : .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        if (unread)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.secondPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      notification.body,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: colors.textSecondary,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: dark ? .18 : .10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'notification_type_${notification.type.name}'.tr(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                        if (notification.projectName != null)
                          Text(
                            notification.projectName!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (actionKey != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          Text(
                            actionKey.tr(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondPrimary,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.secondPrimary,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip:
                    (unread
                            ? 'notifications_mark_read'
                            : 'notifications_mark_unread')
                        .tr(),
                visualDensity: VisualDensity.compact,
                onPressed: onToggleRead,
                icon: Icon(
                  unread
                      ? Icons.mark_email_read_outlined
                      : Icons.mark_email_unread_outlined,
                  size: 20,
                  color: unread
                      ? AppColors.secondPrimary
                      : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, Color) _appearance(NotificationType type) => switch (type) {
    NotificationType.visitScheduled => (
      Icons.event_available_outlined,
      AppColors.primary,
    ),
    NotificationType.inspectionReportReady => (
      Icons.description_outlined,
      AppColors.primary,
    ),
    NotificationType.confirmationScheduled => (
      Icons.event_repeat_outlined,
      AppColors.warning09,
    ),
    NotificationType.confirmationReportReady => (
      Icons.verified_outlined,
      AppColors.secondPrimary,
    ),
    NotificationType.tourReady => (Icons.threesixty_rounded, AppColors.primary),
    NotificationType.paymentReminder => (
      Icons.add_home_work_outlined,
      AppColors.secondPrimary,
    ),
    NotificationType.general => (Icons.notifications_outlined, AppColors.muted),
  };

  String? _actionKey(ClientNotification notification) {
    if (notification.type == NotificationType.paymentReminder &&
        notification.projectId == null) {
      return 'notification_action_request';
    }
    if (notification.projectId == null) return null;
    return switch (notification.targetTab) {
      ProjectTab.notes => 'notification_action_notes',
      ProjectTab.tour => 'notification_action_tour',
      ProjectTab.plan => 'notification_action_plan',
      _ => 'notification_action_overview',
    };
  }
}
