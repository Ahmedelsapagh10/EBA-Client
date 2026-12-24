import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import '../widgets/addons_options.dart';
import '../widgets/order_receipt.dart';
import '../widgets/payment_form.dart';
import '../widgets/property_form.dart';
import '../widgets/package_options.dart';
import '../widgets/package_options_empty.dart';
import '../widgets/package_options_loading.dart';
import '../widgets/quotation_payment_view.dart';
import '../widgets/request_footer.dart';
import '../widgets/request_header.dart';

class RequestScreen extends StatelessWidget {
  const RequestScreen({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<RequestCubit, RequestState>(
    listener: (context, state) {},
    builder: (context, state) {
      final cubit = context.read<RequestCubit>();
      final receipt = state.step == RequestStep.receipt;
      final colors = ThemeHelper.colorsOf(context);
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
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: colors.surface,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  RequestHeader(
                    step: state.step,
                    steps: state.visibleSteps,
                    onBack: state.busy
                        ? null
                        : () => Navigator.pop(context, receipt),
                    showSteps:
                        !receipt &&
                        MediaQuery.viewInsetsOf(context).bottom == 0,
                  ),
                  if (state.catalog == null)
                    Expanded(
                      child: state.busy
                          ? const PackageOptionsLoading()
                          : PackageOptionsEmpty(onRetry: cubit.load),
                    )
                  else ...[
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: state.busy,
                        child: SingleChildScrollView(
                          key: ValueKey(state.step),
                          child: Material(
                            type: MaterialType.transparency,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                              child: switch (state.step) {
                                RequestStep.package => const PackageOptions(),
                                RequestStep.details => const PropertyForm(),
                                RequestStep.addons => const AddonsOptions(),
                                RequestStep.payment =>
                                  state.usesLocationLookups &&
                                          state.quotation != null
                                      ? const QuotationPaymentView()
                                      : const PaymentForm(),
                                RequestStep.receipt => const OrderReceipt(),
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    RequestFooter(state: state),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
