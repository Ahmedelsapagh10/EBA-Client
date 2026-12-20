import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import '../../data/model/inspection_order.dart';
import 'order_fields.dart';

String amount(int halalas) =>
    '${(halalas / 100).toStringAsFixed(halalas % 100 == 0 ? 0 : 2)} ${'sar'.tr()}';

class PaymentForm extends StatelessWidget {
  const PaymentForm({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<RequestCubit>().state;
    final quote = state.quote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('invoice'.tr(), style: Theme.of(context).textTheme.titleMedium),
        const OrderChoice('invoice', ['simple_invoice', 'tax_invoice']),
        if (state.taxInvoice)
          for (final field in billingFields)
            OrderField(field, key: ValueKey(field)),
        Text('payment'.tr(), style: Theme.of(context).textTheme.titleMedium),
        const OrderChoice('payment', ['card', 'stc', 'sadad']),
        if (state.sadad)
          const OrderField('national_id', key: ValueKey('national_id')),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  (state.package == 'custom' ? 'custom_package' : state.package)
                      .tr(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                for (final service in state.included)
                  Text('✓  ${service.key.tr()}'),
                const SizedBox(height: 14),
                Text(state.large ? '${state.value('size')} m²' : 'small'.tr()),
                if (state.large)
                  Text(
                    '${'area_factor'.tr()} × ${(int.parse(state.value('size').trim()) / 400).toStringAsFixed(4)}',
                  ),
                for (final item in [
                  ('base_price', quote.base),
                  ('subtotal', quote.subtotal),
                  ('tax', quote.tax),
                  ('total', quote.total),
                ])
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      item.$1.tr() +
                          (item.$1 == 'tax'
                              ? ' (${state.catalog!.taxPercent}%)'
                              : ''),
                    ),
                    subtitle: Text(amount(item.$2)),
                  ),
              ],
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
    return Column(
      children: [
        Icon(
          switch (result.status) {
            PaymentStatus.paid => Icons.check_circle,
            PaymentStatus.due => Icons.receipt_long,
            PaymentStatus.pending => Icons.schedule,
            PaymentStatus.cancelled ||
            PaymentStatus.failed => Icons.error_outline,
          },
          color: result.accepted || result.status == PaymentStatus.pending
              ? Colors.teal
              : Theme.of(context).colorScheme.error,
          size: 70,
        ),
        Text(
          'payment_${result.status.name}'.tr(),
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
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
        if (result.reference != null)
          ListTile(
            title: Text('reference'.tr()),
            subtitle: SelectableText(result.reference!),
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
        ListTile(
          title: Text(
            (state.package == 'custom' ? 'custom_package' : state.package).tr(),
          ),
          subtitle: Text(
            '${state.value('city')} · ${state.value('purposeLabel')}',
          ),
        ),
        ListTile(
          title: Text('payment'.tr()),
          subtitle: Text(
            '${state.value('payment').tr()} · ${state.value('invoice').tr()}',
          ),
        ),
        if (result.accepted) ...[
          ListTile(
            title: Text(
              (result.status == PaymentStatus.due ? 'due' : 'paid').tr(),
            ),
            subtitle: Text(amount(state.quote.total)),
          ),
          if (result.project != null) Text('pending_visit'.tr()),
        ],
        if (result.accepted && result.project != null)
          FilledButton(
            onPressed: () => Navigator.pop(context, result.project),
            child: Text('open_project'.tr()),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('back_projects'.tr()),
        ),
      ],
    );
  }
}
