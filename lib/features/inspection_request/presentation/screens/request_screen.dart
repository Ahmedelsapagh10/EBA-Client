import '../widgets/package_options.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import '../widgets/order_fields.dart';
import '../widgets/order_summary.dart';

class RequestScreen extends StatelessWidget {
  const RequestScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<RequestCubit, RequestState>(
    builder: (context, state) {
      final cubit = context.read<RequestCubit>();
      final receipt = state.step == RequestStep.receipt;
      final payment = state.step == RequestStep.payment;
      void back() {
        if (receipt || state.step == RequestStep.package) {
          Navigator.pop(context, receipt);
        } else {
          cubit.back();
        }
      }

      return PopScope<Object?>(
        canPop: !state.busy && (state.step == RequestStep.package || receipt),
        onPopInvokedWithResult: (popped, _) {
          if (!popped && !state.busy) back();
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary49,
            foregroundColor: Colors.white,
            leading: BackButton(onPressed: state.busy ? () {} : back),
            title: Text('new_request'.tr()),
          ),
          body: SafeArea(
            child: state.catalog == null
                ? Center(
                    child: state.busy
                        ? const CircularProgressIndicator()
                        : TextButton(
                            onPressed: cubit.load,
                            child: Text(
                              '${'service_unavailable'.tr()} · ${'retry'.tr()}',
                            ),
                          ),
                  )
                : Column(
                    children: [
                      if (MediaQuery.viewInsetsOf(context).bottom == 0 &&
                          !receipt)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              for (final s in RequestStep.values)
                                Expanded(
                                  child: Column(
                                    children: [
                                      LinearProgressIndicator(
                                        value: s.index <= state.step.index
                                            ? 1
                                            : 0,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        s.name.tr(),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelSmall,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: AbsorbPointer(
                          absorbing: state.busy,
                          child: ListView(
                            key: ValueKey(state.step),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            children: [
                              switch (state.step) {
                                RequestStep.package => const PackageOptions(),
                                RequestStep.details => PropertyForm(),
                                RequestStep.payment => PaymentForm(),
                                RequestStep.receipt => OrderReceipt(),
                              },
                            ],
                          ),
                        ),
                      ),
                      if (!receipt)
                        Material(
                          color: Theme.of(context).colorScheme.surface,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                if (state.errors.isNotEmpty)
                                  Text(
                                    (state.errors['form'] ??
                                            state.errors['package'] ??
                                            'review_fields')
                                        .tr(),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ),
                                if (!payment && state.package.isNotEmpty)
                                  Text(
                                    'tax_excluded'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                if (state.package.isNotEmpty)
                                  Text(
                                    '${(payment ? 'total' : 'subtotal').tr()} · ${amount(payment ? state.quote.total : state.quote.subtotal)}',
                                    textAlign: TextAlign.center,
                                  ),
                                if (state.busy)
                                  const LinearProgressIndicator()
                                else
                                  Row(
                                    children: [
                                      if (state.step != RequestStep.package)
                                        TextButton(
                                          onPressed: cubit.back,
                                          child: Text('previous'.tr()),
                                        ),
                                      Expanded(
                                        child: FilledButton(
                                          onPressed: () {
                                            FocusScope.of(context).unfocus();
                                            final purpose = state.value(
                                              'purpose',
                                            );
                                            cubit.next(
                                              context.locale.languageCode,
                                              packageLabel:
                                                  state.package.isEmpty
                                                  ? ''
                                                  : (state.package == 'custom'
                                                            ? 'custom_package'
                                                            : state.package)
                                                        .tr(),
                                              purposeLabel: purpose == 'other'
                                                  ? state.value('reason')
                                                  : purpose.isEmpty
                                                  ? ''
                                                  : purpose.tr(),
                                            );
                                          },
                                          child: Text(
                                            (payment
                                                    ? (state.sadad
                                                          ? 'create_sadad'
                                                          : 'pay')
                                                    : 'next')
                                                .tr(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      );
    },
  );
}
