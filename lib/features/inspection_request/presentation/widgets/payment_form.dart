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

class PaymentForm extends StatelessWidget {
  const PaymentForm({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RequestCubit>().state;
    final colors = ThemeHelper.colorsOf(context);
    final quote = state.quote;
    return Column(
      spacing: 14,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderLabel('payment'.tr(), heading: true),
        const OrderChoice('invoice', [
          'simple_invoice',
          'tax_invoice',
        ], label: 'request_invoice_type'),
        if (state.taxInvoice)
          for (final field in billingFields)
            OrderField(field, key: ValueKey(field)),
        const OrderChoice('payment', [
          'card',
          'stc',
          'sadad',
        ], label: 'request_payment_method'),
        if (state.sadad)
          const OrderField('national_id', key: ValueKey('national_id'))
        else if (state.value('payment').isNotEmpty)
          Row(
            spacing: 8,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 16,
                color: colors.textSecondary,
              ),
              Expanded(
                child: Text(
                  'request_payment_note'.tr(),
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
        OrderSummaryCard(
          rows: [
            (
              'area'.tr(),
              state.large
                  ? '\u2066${state.value('size').trim()} m²\u2069'
                  : 'small'.tr(),
            ),
            if (state.large) ('base_price'.tr(), formatOrderAmount(quote.base)),
            ('subtotal'.tr(), formatOrderAmount(quote.subtotal)),
            (
              '${'tax'.tr()} (${state.catalog!.taxPercent}%)',
              formatOrderAmount(quote.tax),
            ),
          ],
          total: ('total'.tr(), formatOrderAmount(quote.total)),
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Text(
                state.package == 'custom'
                    ? orderPackageName(state, context.locale.languageCode)
                    : 'request_package_title'.tr(
                        args: [
                          orderPackageName(state, context.locale.languageCode),
                        ],
                      ),
                style: TextStyle(
                  color: requestTitleColor(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final service in state.included)
                Row(
                  spacing: 5,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check, size: 14, color: colors.secondary),
                    Expanded(
                      child: Text(
                        service.localizedName(context.locale.languageCode) ??
                            service.key.tr(),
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
        ),
      ],
    );
  }
}
