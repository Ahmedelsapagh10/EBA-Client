import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import '../screens/payment_webview_screen.dart';
import 'order_summary.dart' show formatOrderAmount, orderPackageName;
import 'order_form_style.dart' show requestTitleColor;

class RequestFooter extends StatelessWidget {
  const RequestFooter({
    required this.state,
    required this.keyboardVisible,
    super.key,
  });

  final RequestState state;
  final bool keyboardVisible;

  void _next(BuildContext context) {
    FocusScope.of(context).unfocus();
    final lang = context.locale.languageCode;
    final purpose = state.value('purpose');
    final purposeLabel = state.isOtherPurpose
        ? state.value('reason')
        : state.value('purpose_label').isNotEmpty
        ? state.value('purpose_label')
        : purpose.isEmpty
        ? ''
        : purpose.tr();
    context.read<RequestCubit>().next(
      lang,
      packageLabel: orderPackageName(state, lang),
      purposeLabel: purposeLabel,
    );
  }

  Future<void> _openCheckout(BuildContext context) async {
    final quotation = state.quotation;
    if (quotation == null || quotation.paymentLink.isEmpty) return;
    final cubit = context.read<RequestCubit>();
    final paid = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            PaymentWebViewScreen(paymentLink: quotation.paymentLink),
      ),
    );
    if (!context.mounted) return;
    if (paid == true) {
      cubit.completeWebPayment();
    } else {
      cubit.markWebPaymentIncomplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final first = state.step == RequestStep.package;
    final addons = state.step == RequestStep.addons;
    final payment = state.step == RequestStep.payment;
    final receipt = state.step == RequestStep.receipt;
    final webCheckout =
        payment && state.usesLocationLookups && state.quotation != null;
    final createSadad = payment && state.sadad && !webCheckout;
    final project = state.result?.project;
    final label =
        (receipt
                ? 'open_project'
                : createSadad
                ? 'create_sadad'
                : payment
                ? 'request_pay_now'
                : 'request_next')
            .tr();
    final icon = receipt
        ? Icons.visibility_outlined
        : payment
        ? (createSadad ? null : Icons.lock_outline)
        : Icons.arrow_forward_rounded;
    final radius = BorderRadius.circular(12);
    final error =
        state.errors['form'] ?? state.errors['package'] ?? 'review_fields';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final nextButton = FilledButton(
      style: FilledButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: colors.fixedPrimary,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      onPressed: receipt
          ? () => Navigator.pop(context, project)
          : webCheckout
          ? () => _openCheckout(context)
          : () => _next(context),
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: icon == null ? 0 : 24),
              child: Text(label, textAlign: TextAlign.center),
            ),
            if (icon != null)
              PositionedDirectional(end: 0, child: Icon(icon, size: 18)),
          ],
        ),
      ),
    );
    final previousButton = first
        ? const SizedBox.shrink()
        : Center(
            child: TextButton(
              onPressed: state.busy ? null : context.read<RequestCubit>().back,
              style: TextButton.styleFrom(
                minimumSize: const Size(72, 48),
                foregroundColor: requestTitleColor(context),
              ),
              child: Text('previous'.tr()),
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderColor)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.fromLTRB(14, 11, 14, keyboardVisible ? 10 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!receipt &&
                (state.errors.containsKey('form') ||
                    state.errors.containsKey('package')))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  error.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.error),
                ),
              ),
            if (receipt)
              Row(
                spacing: 8,
                children: [
                  Flexible(
                    child: OutlinedButton(
                      onPressed: state.busy
                          ? null
                          : () => Navigator.pop(context, true),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: radius),
                        side: BorderSide(color: colors.borderColor),
                        foregroundColor: requestTitleColor(context),
                        minimumSize: const Size(0, 44),
                      ),
                      child: Text('back_projects'.tr()),
                    ),
                  ),
                  if (!state.busy &&
                      state.result?.accepted == true &&
                      project != null)
                    Flexible(child: nextButton),
                ],
              )
            else ...[
              if (!keyboardVisible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PackageTotal(
                    state.package.isEmpty
                        ? null
                        : payment
                        ? state.payableTotalHalalas
                        : addons
                        ? state.quote.total
                        : state.quote.subtotal,
                    payment: payment,
                    taxIncluded:
                        payment || (addons && !state.usesLocationLookups),
                  ),
                ),
              if (state.busy)
                const LoadingShimmerBlock(height: 48, radius: 12)
              else
                nextButton,
              if (reduceMotion)
                previousButton
              else
                AnimatedSize(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: previousButton,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PackageTotal extends StatelessWidget {
  const _PackageTotal(
    this.halalas, {
    required this.payment,
    required this.taxIncluded,
  });

  final int? halalas;
  final bool payment;
  final bool taxIncluded;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final total = halalas;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 38),
      child: total == null
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'request_choose_package_for_total'.tr(),
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (payment ? 'request_amount_due' : 'request_total').tr(),
                        style: TextStyle(
                          fontSize: 14,
                          color: requestTitleColor(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        (taxIncluded ? 'request_vat_included' : 'tax_excluded')
                            .tr(),
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Text(
                    formatOrderAmount(total),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 20,
                      color: requestTitleColor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
