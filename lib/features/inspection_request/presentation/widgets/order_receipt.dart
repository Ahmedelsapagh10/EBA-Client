import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../cubit/request_cubit.dart';
import '../../data/model/inspection_order.dart';
import 'order_form_style.dart';
import 'order_summary.dart';

class OrderReceipt extends StatelessWidget {
  const OrderReceipt({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RequestCubit>().state;
    final result = state.result!;
    final colors = ThemeHelper.colorsOf(context);
    final paid = result.status == PaymentStatus.paid;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 26, 6, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: switch (result.status) {
                PaymentStatus.failed || PaymentStatus.cancelled => colors.error,
                _ => colors.secondary,
              },
              foregroundColor: Colors.white,
              child: Icon(switch (result.status) {
                PaymentStatus.paid => Icons.check_rounded,
                PaymentStatus.due => Icons.receipt_long,
                PaymentStatus.pending => Icons.schedule,
                _ => Icons.error_outline,
              }, size: 44),
            ),
          ),
          Text(
            (paid ? 'request_received' : 'payment_${result.status.name}').tr(),
            style: TextStyle(
              color: requestTitleColor(context),
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          if (result.reference case final reference?)
            SelectableText.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${'reference'.tr()} '),
                  TextSpan(
                    text: '\u2066$reference\u2069',
                    style: TextStyle(
                      color: requestTitleColor(context),
                      fontWeight: FontWeight.w700,
                      backgroundColor: colors.borderColor,
                    ),
                  ),
                  if (result.project != null)
                    TextSpan(text: ' · ${'pending_visit'.tr()}'),
                ],
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.9,
                color: colors.textSecondary,
              ),
            )
          else if (result.project != null)
            Text('pending_visit'.tr(), textAlign: TextAlign.center),
          if (state.canRefreshPayment)
            if (state.busy)
              const Center(child: LoadingShimmerBlock(width: 130, height: 36))
            else
              TextButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text('check_payment'.tr()),
                onPressed: () => context.read<RequestCubit>().refreshPayment(
                  context.locale.languageCode,
                ),
              ),
          if (state.errors['form'] case final String error)
            Text(
              error.tr(),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (result.paymentNumber != null) ...[
            ListTile(
              title: Text('payment_number'.tr()),
              subtitle: SelectableText(result.paymentNumber!),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () async {
                  try {
                    await Clipboard.setData(
                      ClipboardData(text: result.paymentNumber!),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('copied'.tr())));
                    }
                  } on PlatformException {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('action_error'.tr())),
                      );
                    }
                  }
                },
              ),
            ),
            if (result.status == PaymentStatus.due) Text('payment_info'.tr()),
            if (result.biller != null || result.billerCode != null)
              ListTile(
                title: Text('biller'.tr()),
                subtitle: Text(
                  [result.biller, result.billerCode].nonNulls.join(' · '),
                ),
              ),
          ],

          OrderSummaryCard(
            rows: [
              (
                'package'.tr(),
                orderPackageName(state, context.locale.languageCode),
              ),
              ('city'.tr(), state.value('city')),
              (
                'purpose'.tr(),
                state.value('purposeLabel').isNotEmpty
                    ? state.value('purposeLabel')
                    : state.isOtherPurpose
                    ? state.value('reason')
                    : state.value('purpose_label'),
              ),
              if (!paid && state.value('payment').isNotEmpty)
                ('payment'.tr(), state.value('payment').tr()),
            ],
            total: result.accepted
                ? (
                    (paid ? 'paid' : 'due').tr(),
                    formatOrderAmount(
                      result.quotation?.quotationCostHalalas ??
                          state.quote.total,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
