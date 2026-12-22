import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notifications_state.dart';

class NotificationFilters extends StatelessWidget {
  const NotificationFilters({
    required this.filter,
    required this.totalCount,
    required this.unreadCount,
    required this.onChanged,
    super.key,
  });

  final NotificationFilter filter;
  final int totalCount;
  final int unreadCount;
  final ValueChanged<NotificationFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text('${'all'.tr()} ($totalCount)'),
            selected: filter == NotificationFilter.all,
            onSelected: (_) => onChanged(NotificationFilter.all),
          ),
          ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Text('notifications_unread'.tr()),
                if (unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: filter == NotificationFilter.unread
                          ? Colors.white
                          : AppColors.secondPrimary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$unreadCount',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: filter == NotificationFilter.unread
                            ? colors.primary
                            : Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            selected: filter == NotificationFilter.unread,
            onSelected: (_) => onChanged(NotificationFilter.unread),
          ),
        ],
      ),
    );
  }
}
