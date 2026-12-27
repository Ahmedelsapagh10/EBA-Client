import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/request_content_state.dart';

class PackageOptionsEmpty extends StatelessWidget {
  const PackageOptionsEmpty({required this.onRetry, super.key});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? colors.textPrimary : AppColors.primary49;
    final muted = TextStyle(color: colors.textSecondary, fontSize: 13);

    return RefreshIndicator(
      onRefresh: onRetry,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillViewport(
            delegate: SliverChildListDelegate([
              RequestContentState.error(onRetry: onRetry),
            ]),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'choose_package'.tr(),
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('package_hint'.tr(), style: muted),
                  const SizedBox(height: 16),
                  for (final key in ['comprehensive', 'advanced', 'basic']) ...[
                    _EmptyPackageCard(
                      title: key.tr(),
                      description: '${key}_description'.tr(),
                    ),
                    const SizedBox(height: 12),
                  ],
                  DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      radius: const Radius.circular(14),
                      dashPattern: const [3, 2],
                      padding: EdgeInsets.zero,
                      color: colors.borderColor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        spacing: 6,
                        children: [
                          Row(
                            spacing: 8,
                            children: [
                              Icon(
                                Icons.add,
                                size: 18,
                                color: colors.textSecondary,
                              ),
                              Expanded(
                                child: Text(
                                  'custom'.tr(),
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'custom_description'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.textSecondary.withValues(alpha: .8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPackageCard extends StatelessWidget {
  const _EmptyPackageCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Opacity(
      opacity: .62,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dark ? colors.background : const Color(0xfff8fafc),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.borderColor, width: 2),
                  ),
                ),
              ],
            ),
            Text(
              description,
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
            Text(
              '— ${'riyal'.tr()}',
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
