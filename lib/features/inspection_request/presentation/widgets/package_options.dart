import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/request_cubit.dart';
import '../../data/model/inspection_order.dart';
import 'custom_package.dart';

class PackageOptions extends StatelessWidget {
  const PackageOptions({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final state = context.watch<RequestCubit>().state;
    final catalog = state.catalog!;
    final muted = TextStyle(
      color: colors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w400,
    );
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: dark ? colors.textPrimary : AppColors.primary49,
        height: 1.5,
        letterSpacing: 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'choose_package'.tr(),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text('package_hint'.tr(), style: muted.copyWith(fontSize: 13.5)),
          if (catalog.categories.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final category in catalog.categories)
                    ChoiceChip(
                      label: Text(
                        category.localizedName(context.locale.languageCode),
                      ),
                      selected: state.selectedCategoryId == category.id,
                      onSelected: (_) => context
                          .read<RequestCubit>()
                          .selectCategory(category.id),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          for (final package in state.visiblePackages) ...[
            _PackageCard(
              package: package,
              selected: state.package == package.key,
              services: catalog.services,
            ),
            const SizedBox(height: 12),
          ],
          CustomPackage(state: state),
          const SizedBox(height: 12),
          Text('package_vat_note'.tr(), style: muted),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.selected,
    required this.services,
  });

  final InspectionPackage package;
  final bool selected;
  final List<Service> services;
  static final _price = NumberFormat.decimalPattern('en');

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final lang = context.locale.languageCode;
    final radius = BorderRadius.circular(16);
    final muted = TextStyle(
      color: colors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w400,
    );
    final accent = colors.secondary;
    final title = package.localizedName(lang) ?? package.key.tr();
    final description =
        package.localizedDescription(lang) ?? '${package.key}_description'.tr();
    final category = package.localizedCategory(lang);
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Ink(
        decoration: BoxDecoration(
          color: selected
              ? Color.alphaBlend(accent.withValues(alpha: 0.04), colors.surface)
              : colors.surface,
          border: Border.all(color: selected ? accent : colors.borderColor),
          borderRadius: radius,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.13),
                    spreadRadius: 4,
                  ),
                ]
              : null,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () =>
              context.read<RequestCubit>().edit('package', package.key),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (category != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary49,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? accent : const Color(0xffc3cedd),
                          width: selected ? 6 : 2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(description, style: muted),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 5,
                  children: [
                    Text(
                      _price.format(package.riyals),
                      style: const TextStyle(
                        fontSize: 22,
                        height: 32 / 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'riyal'.tr(),
                      style: muted.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (selected)
                  Column(
                    spacing: 6,
                    children: [
                      for (final service in services)
                        if (!service.extra)
                          _ServiceRow(
                            service,
                            package.included.contains(service.key),
                          ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow(this.service, this.included);

  final Service service;
  final bool included;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final lang = context.locale.languageCode;
    return Row(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          included ? Icons.check : Icons.close,
          color: included ? colors.secondary : const Color(0xffc9d1dd),
          size: 15,
        ),
        Expanded(
          child: Text(
            service.localizedName(lang) ?? service.key.tr(),
            style: TextStyle(
              fontSize: 12,
              color: included ? colors.textPrimary : const Color(0xffaab3c2),
            ),
          ),
        ),
      ],
    );
  }
}
