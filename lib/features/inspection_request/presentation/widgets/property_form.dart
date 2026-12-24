import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import 'order_choice.dart';
import 'order_fields.dart';
import 'order_form_style.dart';
import 'order_summary.dart';
import 'paginated_lookup_sheet.dart';

class PropertyForm extends StatelessWidget {
  const PropertyForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    final colors = ThemeHelper.colorsOf(context);
    final lang = context.locale.languageCode;
    final catalog = state.catalog!;
    final package = orderPackageName(state, lang);

    Widget dropdown(String key, List<String> options) => Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderLabel(key.tr()),
        DropdownButtonFormField<String>(
          key: ValueKey(key),
          isExpanded: true,
          initialValue: state.values[key],
          decoration: orderFieldDecoration(
            context,
            'request_choose_$key'.tr(),
            state.errors[key],
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14.5,
            color: colors.textPrimary,
          ),
          items: [
            for (final item in options)
              DropdownMenuItem(
                value: item,
                child: Text(key == 'city' ? item : item.tr()),
              ),
          ],
          onChanged: (v) {
            if (v != null) cubit.edit(key, v);
          },
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OrderLabel('request_details_title'.tr(), heading: true),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  'request_selected_package'.tr(args: [package]),
                  style: TextStyle(color: colors.textSecondary, fontSize: 13.5),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => cubit.back(packages: true),
                  child: Text(
                    'edit'.tr(),
                    style: const TextStyle(
                      fontSize: 13,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        for (final key in ['name', 'phone', 'email'])
          OrderField(key, key: ValueKey(key)),
        if (state.usesLocationLookups) ...[
          _LookupSelectorField(
            key: const ValueKey('region_id'),
            label: 'region'.tr(),
            hint: 'request_choose_region'.tr(),
            valueText: state.value('region_label'),
            errorKey: state.errors['region_id'],
            onTap: () async {
              final picked = await showPaginatedLookupSheet(
                context,
                title: 'region'.tr(),
                language: lang,
                initialItems: catalog.regions,
                initialHasMore: catalog.regionsHasMore,
                selectedId: state.selectedRegionId,
                loadPage: (page, query) =>
                    cubit.fetchRegions(page: page, search: query),
              );
              if (picked != null && context.mounted) {
                cubit.selectRegion(picked, lang);
              }
            },
          ),
          _LookupSelectorField(
            key: const ValueKey('city_id'),
            label: 'city'.tr(),
            hint: state.selectedRegionId == null
                ? 'select_region_first'.tr()
                : 'request_choose_city'.tr(),
            valueText: state.value('city'),
            errorKey: state.errors['city_id'],
            enabled: state.selectedRegionId != null,
            onTap: () async {
              final picked = await showPaginatedLookupSheet(
                context,
                title: 'city'.tr(),
                language: lang,
                selectedId: state.selectedCityId,
                loadPage: (page, query) => cubit.fetchCities(
                  page: page,
                  search: query,
                  language: lang,
                ),
              );
              if (picked != null && context.mounted) {
                cubit.selectCity(picked, lang);
              }
            },
          ),
          _LookupSelectorField(
            key: const ValueKey('district_id'),
            label: 'district'.tr(),
            hint: state.selectedCityId == null
                ? 'select_city_first'.tr()
                : 'request_choose_district'.tr(),
            valueText: state.value('district_label'),
            errorKey: state.errors['district_id'],
            enabled: state.selectedCityId != null,
            onTap: () async {
              final picked = await showPaginatedLookupSheet(
                context,
                title: 'district'.tr(),
                language: lang,
                selectedId: state.selectedDistrictId,
                loadPage: (page, query) =>
                    cubit.fetchDistricts(page: page, search: query),
              );
              if (picked != null && context.mounted) {
                cubit.selectDistrict(picked, lang);
              }
            },
          ),
        ] else if (catalog.cities.isNotEmpty)
          dropdown('city', catalog.cities)
        else
          const OrderField('city', key: ValueKey('city')),
        const OrderChoice('area', [
          'small',
          'large',
        ], label: 'request_area_question'),
        if (state.large) ...[
          const OrderField('size', key: ValueKey('size')),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: colors.secondary,
            value: state.value('confirmed') == 'yes',
            title: Text(
              'confirmed'.tr(),
              style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
            ),
            subtitle: state.errors['confirmed'] == null
                ? null
                : Text('required'.tr(), style: TextStyle(color: colors.error)),
            onChanged: (b) => cubit.edit('confirmed', b == true ? 'yes' : 'no'),
          ),
        ],
        if (catalog.purposes.isNotEmpty || state.usesLocationLookups)
          _LookupSelectorField(
            key: const ValueKey('purpose'),
            label: 'purpose'.tr(),
            hint: 'request_choose_purpose'.tr(),
            valueText: state.value('purpose_label'),
            errorKey: state.errors['purpose'],
            onTap: () async {
              final picked = await showPaginatedLookupSheet(
                context,
                title: 'purpose'.tr(),
                language: lang,
                initialItems: catalog.purposes,
                initialHasMore: catalog.purposesHasMore,
                selectedId: state.selectedPurposeId,
                loadPage: (page, query) => cubit.fetchPurposeExaminations(
                  page: page,
                  search: query,
                  language: lang,
                ),
              );
              if (picked != null && context.mounted) {
                cubit.selectPurpose(picked, lang);
              }
            },
          )
        else
          dropdown('purpose', purposes),
        const OrderField('floors', key: ValueKey('floors')),
        if (state.isOtherPurpose)
          const OrderField('reason', key: ValueKey('reason')),
      ],
    );
  }
}

class _LookupSelectorField extends StatelessWidget {
  const _LookupSelectorField({
    required this.label,
    required this.hint,
    required this.valueText,
    required this.errorKey,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String hint;
  final String valueText;
  final String? errorKey;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final hasValue = valueText.trim().isNotEmpty;
    return Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderLabel(label),
        Opacity(
          opacity: enabled ? 1 : 0.6,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: orderFieldDecoration(context, hint, errorKey)
                  .copyWith(
                    suffixIcon: const Icon(Icons.keyboard_arrow_down, size: 18),
                  ),
              isEmpty: !hasValue,
              child: Text(
                hasValue ? valueText : hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14.5,
                  color: hasValue ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
