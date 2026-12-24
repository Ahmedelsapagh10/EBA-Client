import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';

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
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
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
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: dark ? .14 : .06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.error.withValues(alpha: .28)),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Icon(Icons.cloud_off_rounded, color: colors.error, size: 22),
                  Expanded(
                    child: Text(
                      'service_unavailable'.tr(),
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 13,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary49,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(
                      'retry'.tr(),
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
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
                        Icon(Icons.add, size: 18, color: colors.textSecondary),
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
