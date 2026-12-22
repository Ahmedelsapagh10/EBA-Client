import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/loading_shimmer.dart';
import '../data/model/inspection_project.dart';
import '../cubit/main_cubit.dart';

class PortfolioHeader extends StatelessWidget {
  const PortfolioHeader({
    required this.portfolio,
    required this.onNotifications,
    required this.onLogout,
    this.loading = false,
    this.loadingNotifications = false,
    super.key,
  });

  final Portfolio? portfolio;
  final VoidCallback onNotifications;
  final VoidCallback onLogout;
  final bool loading;
  final bool loadingNotifications;

  @override
  Widget build(BuildContext context) {
    final account = portfolio;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primary49],
          ),
        ),
        child: CustomPaint(
          painter: const _HeaderGrid(),
          child: SafeArea(
            bottom: false,
            minimum: const EdgeInsets.only(top: 54),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: Column(
                spacing: 16,
                children: [
                  _accountRow(account?.name),
                  if (account != null)
                    Row(
                      spacing: 8,
                      children: [
                        _Stat(account.projects.length, 'projects'.tr()),
                        _Stat(account.reportCount, 'portfolio_reports'.tr()),
                        _Stat(account.observationCount, 'portfolio_notes'.tr()),
                      ],
                    )
                  else if (loading)
                    const LoadingShimmer(
                      foregroundColor: Colors.white,
                      child: Row(
                        spacing: 8,
                        children: [
                          Expanded(child: ShimmerBlock(height: 42, radius: 14)),
                          Expanded(child: ShimmerBlock(height: 42, radius: 14)),
                          Expanded(child: ShimmerBlock(height: 42, radius: 14)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountRow(String? name) {
    final actionStyle = IconButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: .14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      minimumSize: const Size.square(40),
      iconSize: 20,
    );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'welcome'.tr(),
                style: const TextStyle(
                  color: Color(0xBFFFFFFF),
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              if (name != null)
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else if (loading)
                const LoadingShimmerBlock(
                  width: 136,
                  height: 24,
                  foregroundColor: Colors.white,
                ),
            ],
          ),
        ),
        IconButton(
          style: actionStyle,
          tooltip: 'notifications'.tr(),
          onPressed: loadingNotifications ? null : onNotifications,
          icon: loadingNotifications
              ? const LoadingShimmerBlock(
                  height: 20,
                  width: 20,
                  foregroundColor: Colors.white,
                )
              : const Badge(
                  backgroundColor: AppColors.secondPrimary,
                  alignment: Alignment.topRight,
                  child: Icon(Icons.notifications_outlined),
                ),
        ),
        const SizedBox(width: 2),
        IconButton(
          style: actionStyle,
          tooltip: 'logout'.tr(),
          onPressed: onLogout,
          icon: const Icon(Icons.logout, textDirection: TextDirection.ltr),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.count, this.label);

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      constraints: const BoxConstraints(minHeight: 42),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 4,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 18,
                height: 1.45,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 11.5),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HeaderGrid extends CustomPainter {
  const _HeaderGrid();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0x0FFFFFFF)
      ..strokeWidth = .5;
    for (double x = 40; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = 40; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_HeaderGrid oldDelegate) => false;
}

class ProjectStatusFilter extends StatelessWidget {
  const ProjectStatusFilter({required this.state, super.key});
  final MainState state;
  @override
  Widget build(BuildContext context) {
    final portfolio = state.portfolio!;
    final cubit = context.read<MainCubit>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final status in [
            null,
            ...InspectionStatus.values.where(
              (s) =>
                  s != InspectionStatus.unknown ||
                  portfolio.projects.any((p) => p.status == s),
            ),
          ])
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: 6,
                top: 6,
                bottom: 6,
              ),
              child: ChoiceChip(
                label: Text((status?.translationKey ?? 'all').tr()),
                selected: state.status == status,
                onSelected: (b) => cubit.filter(state.query, b ? status : null),
              ),
            ),
        ],
      ),
    );
  }
}
