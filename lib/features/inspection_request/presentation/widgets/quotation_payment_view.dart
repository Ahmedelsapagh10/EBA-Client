import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import 'order_form_style.dart';
import 'order_summary.dart';

class QuotationPaymentView extends StatelessWidget {
  const QuotationPaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RequestCubit>().state;
    final quotation = state.quotation!;
    final colors = ThemeHelper.colorsOf(context);
    final lang = context.locale.languageCode;
    final location = [
      state.value('region_label'),
      state.value('city'),
      state.value('district_label'),
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    final services = state.isCustom ? state.included : state.selectedAddons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        OrderLabel('payment'.tr(), heading: true),
        OrderSummaryCard(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                state.isCustom
                    ? orderPackageName(state, lang)
                    : 'request_package_title'.tr(
                        args: [orderPackageName(state, lang)],
                      ),
                style: TextStyle(
                  color: requestTitleColor(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final service in services)
                Row(
                  spacing: 5,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check, size: 14, color: colors.secondary),
                    Expanded(
                      child: Text(
                        service.localizedName(lang) ?? service.key.tr(),
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              Divider(color: colors.borderColor),
            ],
          ),
          rows: [
            if (quotation.quotationNo != null)
              ('quotation_number'.tr(), quotation.referenceLabel),
            if (location.isNotEmpty) ('location'.tr(), location),
            ('area'.tr(), '\u2066${state.effectiveArea} m²\u2069'),
            (
              'purpose'.tr(),
              state.isOtherPurpose
                  ? state.value('reason')
                  : state.value('purpose_label'),
            ),
          ],
          total: (
            '${'total'.tr()} (${'request_vat_included'.tr()})',
            formatOrderAmount(quotation.quotationCostHalalas),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.secondary.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.secondary.withValues(alpha: .24)),
          ),
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: colors.secondary,
              ),
              Expanded(
                child: Text(
                  'checkout_redirect_note'.tr(),
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
