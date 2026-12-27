import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routes/app_routes.dart';
import '../../../../config/themes/theme_helper.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../../core/widgets/request_content_state.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../../project/cubit/project_state.dart';
import '../../cubit/notifications_cubit.dart';
import '../../cubit/notifications_state.dart';
import '../../data/model/client_notification.dart';
import '../widgets/notification_card.dart';
import '../widgets/notification_filters.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({required this.portfolio, super.key});

  final Portfolio portfolio;

  void _handleNavigation(BuildContext context, NotificationNavigate state) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    final notification = state.notification;
    if (notification.type == NotificationType.paymentReminder &&
        notification.projectId == null) {
      Navigator.pushNamed(context, Routes.request, arguments: portfolio);
      return;
    }

    if (notification.projectId == null) return;
    final project = state.project;
    if (project == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('notifications_target_unavailable'.tr())),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      Routes.project,
      arguments: ProjectRouteArgs(
        project,
        initialTab: notification.targetTab ?? ProjectTab.overview,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final cubit = context.read<NotificationsCubit>();

    return BlocConsumer<NotificationsCubit, NotificationsState>(
      listener: (context, state) {
        if (state is NotificationNavigate) {
          _handleNavigation(context, state);
        } else if (state is NotificationsError && state.items.isNotEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message.tr())));
        }
      },
      builder: (context, state) {
        final visible = state.visible;
        final isInitialLoading =
            (state is NotificationsLoading || state is NotificationsInitial) &&
            state.items.isEmpty;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            backgroundColor: colors.surface,
            foregroundColor: colors.textPrimary,
            scrolledUnderElevation: 0,
            title: Text(
              state.unreadCount > 0
                  ? 'notifications_unread_count'.tr(
                      args: ['${state.unreadCount}'],
                    )
                  : 'notifications'.tr(),
            ),
            actions: [
              if (state.unreadCount > 0)
                TextButton(
                  onPressed: cubit.markAllAsRead,
                  child: Text('notifications_mark_all_read'.tr()),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: RefreshIndicator(
                  onRefresh: () => cubit.load(context.locale.languageCode),
                  child: isInitialLoading
                      ? const _NotificationsLoading()
                      : state is NotificationsError && state.items.isEmpty
                      ? CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: RequestContentState.error(
                                messageKey: state.message,
                                onRetry: () =>
                                    cubit.load(context.locale.languageCode),
                              ),
                            ),
                          ],
                        )
                      : CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverToBoxAdapter(
                              child: NotificationFilters(
                                filter: state.filter,
                                totalCount: state.items.length,
                                unreadCount: state.unreadCount,
                                onChanged: cubit.setFilter,
                              ),
                            ),
                            if (visible.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: RequestContentState.empty(
                                  messageKey:
                                      state.filter == NotificationFilter.unread
                                      ? 'notifications_no_unread'
                                      : 'no_alerts',
                                  onRetry: () =>
                                      cubit.load(context.locale.languageCode),
                                ),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  24,
                                ),
                                sliver: SliverList.separated(
                                  itemCount: visible.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (_, index) {
                                    final item = visible[index];
                                    return NotificationCard(
                                      key: ValueKey(item.id),
                                      notification: item,
                                      onTap: () => cubit.openNotification(
                                        item,
                                        portfolio: portfolio,
                                        language: context.locale.languageCode,
                                      ),
                                      onToggleRead: () =>
                                          cubit.toggleRead(item),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotificationsLoading extends StatelessWidget {
  const _NotificationsLoading();

  @override
  Widget build(BuildContext context) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    itemCount: 5,
    separatorBuilder: (_, _) => const SizedBox(height: 12),
    itemBuilder: (_, _) => const LoadingShimmerBlock(height: 104, radius: 16),
  );
}
