import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import '../../data/model/inspection_order.dart';
import 'order_form_style.dart';
import 'order_summary.dart';

class AddonsOptions extends StatelessWidget {
  const AddonsOptions({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    final colors = ThemeHelper.colorsOf(context);
    final lang = context.locale.languageCode;
    final addons = state.additionalServices;
    final quote = state.quote;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            OrderLabel('extras'.tr(), heading: true),
            Text(
              'addons_hint'.tr(),
              style: TextStyle(color: colors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.borderColor),
          ),
          child: Column(
            children: [
              for (final (index, service) in addons.indexed) ...[
                if (index != 0) Divider(height: 1, color: colors.borderColor),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: colors.secondary,
                  checkboxShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  side: const BorderSide(color: Color(0xffc3cedd), width: 2),
                  value: state.addons.contains(service.key),
                  title: Text(
                    service.localizedName(lang) ?? service.key.tr(),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  secondary: Text(
                    '${Quote.serviceAdjustedRiyals(service, state.effectiveArea)} ${'riyal'.tr()}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onChanged: (_) => cubit.toggle(service.key),
                ),
              ],
            ],
          ),
        ),
        OrderSummaryCard(
          rows: [
            ('package'.tr(), orderPackageName(state, lang)),
            ('area'.tr(), '\u2066${state.effectiveArea} m²\u2069'),
            if (!state.usesLocationLookups) ...[
              ('subtotal'.tr(), formatOrderAmount(quote.subtotal)),
              (
                '${'tax'.tr()} (${state.catalog!.taxPercent}%)',
                formatOrderAmount(quote.tax),
              ),
            ],
          ],
          total: (
            (state.usesLocationLookups ? 'subtotal' : 'total').tr(),
            formatOrderAmount(quote.total),
          ),
        ),
      ],
    );
  }
}
