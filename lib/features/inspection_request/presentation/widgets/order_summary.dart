import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import '../../data/model/inspection_order.dart';
import 'order_choice.dart';
import 'order_fields.dart';

final _priceFormat = NumberFormat('#,##0.##', 'en');

String amount(int halalas) =>
    '${_priceFormat.format(halalas / 100)} ${'riyal'.tr()}';

String _packageName(RequestState state) =>
    (state.package == 'custom' ? 'custom_package' : state.package).tr();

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
        _SummaryCard(
          rows: [
            (
              'area'.tr(),
              state.large
                  ? '\u2066${state.value('size').trim()} m²\u2069'
                  : 'small'.tr(),
            ),
            if (state.large) ('base_price'.tr(), amount(quote.base)),
            ('subtotal'.tr(), amount(quote.subtotal)),
            (
              '${'tax'.tr()} (${state.catalog!.taxPercent}%)',
              amount(quote.tax),
            ),
          ],
          total: ('total'.tr(), amount(quote.total)),
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Text(
                state.package == 'custom'
                    ? _packageName(state)
                    : 'request_package_title'.tr(args: [_packageName(state)]),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.rows, this.header, this.total});
  final List<(String, String)> rows;
  final Widget? header;
  final (String, String)? total;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? colors.background
            : const Color(0xfff5f7fa),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ?header,
          for (final row in rows) _SummaryRow(row),
          if (total case final row?) ...[
            Divider(height: 5, color: colors.borderColor),
            _SummaryRow(row, total: true),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.row, {this.total = false});
  final (String, String) row;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Row(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            row.$1,
            style: TextStyle(color: colors.textSecondary, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            row.$2,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: total ? requestTitleColor(context) : colors.textPrimary,
              fontSize: total ? 18 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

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
              const LinearProgressIndicator()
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

          _SummaryCard(
            rows: [
              ('package'.tr(), _packageName(state)),
              ('city'.tr(), state.value('city')),
              ('purpose'.tr(), state.value('purposeLabel')),
              if (!paid) ('payment'.tr(), state.value('payment').tr()),
            ],
            total: result.accepted
                ? ((paid ? 'paid' : 'due').tr(), amount(state.quote.total))
                : null,
          ),
        ],
      ),
    );
  }
}
