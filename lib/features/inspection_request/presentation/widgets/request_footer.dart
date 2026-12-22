import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import 'order_summary.dart' show formatOrderAmount;
import 'order_form_style.dart' show requestTitleColor;

class RequestFooter extends StatelessWidget {
  const RequestFooter({required this.state, super.key});

  final RequestState state;

  void _next(BuildContext context) {
    FocusScope.of(context).unfocus();
    final purpose = state.value('purpose');
    final package = state.package == 'custom'
        ? 'custom_package'
        : state.package;
    context.read<RequestCubit>().next(
      context.locale.languageCode,
      packageLabel: package.isEmpty ? '' : package.tr(),
      purposeLabel: purpose == 'other'
          ? state.value('reason')
          : purpose.isEmpty
          ? ''
          : purpose.tr(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final first = state.step == RequestStep.package;
    final payment = state.step == RequestStep.payment;
    final receipt = state.step == RequestStep.receipt;
    final project = state.result?.project;
    final label = receipt
        ? 'open_project'.tr()
        : payment
        ? (state.sadad
              ? 'create_sadad'.tr()
              : 'request_pay_amount'.tr(
                  args: [formatOrderAmount(state.quote.total)],
                ))
        : 'request_next'.tr();
    final radius = BorderRadius.circular(12);
    final error =
        state.errors['form'] ?? state.errors['package'] ?? 'review_fields';

    final nextButton = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primary49],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40152949),
            offset: Offset(0, 6),
            blurRadius: 16,
          ),
        ],
      ),
      child: FilledButton(
        style: FilledButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.transparent,
          minimumSize: const Size(76, 43),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        onPressed: receipt
            ? () => Navigator.pop(context, project)
            : () => _next(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (receipt) const Icon(Icons.visibility_outlined, size: 18),
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
            ),
            if (!payment && !receipt) const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderColor)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.fromLTRB(
          14,
          11,
          14,
          MediaQuery.viewInsetsOf(context).bottom > 0 ? 10 : 24,
        ),
        child: Column(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!receipt &&
                (state.errors.containsKey('form') ||
                    state.errors.containsKey('package')))
              Text(
                error.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.error),
              ),
            if (state.busy && !receipt)
              const LoadingShimmerBlock(height: 43, radius: 12)
            else
              Row(
                spacing: 8,
                children: [
                  if (!first)
                    Flexible(
                      flex: 3,
                      child: OutlinedButton(
                        onPressed: state.busy
                            ? null
                            : receipt
                            ? () => Navigator.pop(context, true)
                            : context.read<RequestCubit>().back,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: radius),
                          side: BorderSide(color: colors.borderColor),
                          foregroundColor: requestTitleColor(context),
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Row(
                          spacing: 6,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!receipt)
                              const Icon(Icons.chevron_left, size: 16),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  (receipt ? 'back_projects' : 'previous').tr(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!receipt)
                    Expanded(
                      flex: first ? 1 : 4,
                      child: state.package.isEmpty
                          ? const SizedBox.shrink()
                          : _PackageTotal(
                              payment
                                  ? state.quote.total
                                  : state.quote.subtotal,
                              taxIncluded: payment,
                            ),
                    ),
                  if (first)
                    nextButton
                  else if (!receipt ||
                      (!state.busy &&
                          state.result?.accepted == true &&
                          project != null))
                    Flexible(
                      flex: receipt
                          ? 3
                          : payment
                          ? 5
                          : 3,
                      child: receipt
                          ? nextButton
                          : Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: nextButton,
                            ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _PackageTotal extends StatelessWidget {
  const _PackageTotal(this.halalas, {required this.taxIncluded});

  final int halalas;
  final bool taxIncluded;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              text: "${'request_total'.tr()} ",
              children: [
                TextSpan(
                  text: formatOrderAmount(halalas),
                  style: TextStyle(
                    color: dark ? colors.textPrimary : colors.fixedPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            (taxIncluded ? 'request_vat_included' : 'tax_excluded').tr(),
            style: TextStyle(color: colors.textSecondary, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
