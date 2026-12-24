import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/request_state.dart';

class RequestHeader extends StatelessWidget {
  const RequestHeader({
    required this.step,
    required this.onBack,
    required this.showSteps,
    this.steps = RequestStep.values,
    super.key,
  });

  final RequestStep step;
  final VoidCallback? onBack;
  final bool showSteps;
  final List<RequestStep> steps;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final titleColor = Theme.of(context).brightness == Brightness.dark
        ? colors.textPrimary
        : AppColors.primary49;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            spacing: 10,
            children: [
              IconButton.outlined(
                onPressed: onBack,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                style: IconButton.styleFrom(
                  foregroundColor: titleColor,
                  side: BorderSide(color: colors.borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.close, size: 18),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'new_request'.tr(),
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15.5,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'request_subtitle'.tr(),
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 11,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: colors.borderColor),
        if (showSteps)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, item) in steps.indexed)
                  Expanded(
                    child: _StepIndicator(
                      item,
                      step,
                      displayIndex: index,
                      total: steps.length,
                      currentIndex: steps.indexOf(step),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator(
    this.step,
    this.current, {
    required this.displayIndex,
    required this.total,
    required this.currentIndex,
  });

  final RequestStep step, current;
  final int displayIndex, total, currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = step == current;
    final done = currentIndex > displayIndex;
    final inactive = dark ? colors.background : const Color(0xffeef1f6);
    final fill = done
        ? colors.secondary
        : active
        ? colors.fixedPrimary
        : inactive;

    Widget connector(bool visible, bool completed) => Expanded(
      child: Container(
        height: 2,
        color: !visible
            ? null
            : completed
            ? colors.secondary
            : colors.borderColor,
      ),
    );

    return Semantics(
      selected: active,
      child: Column(
        spacing: 6,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  connector(displayIndex > 0, done || active),
                  connector(displayIndex < total - 1, done),
                ],
              ),
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  boxShadow: active
                      ? const [
                          BoxShadow(color: Color(0x2231538e), spreadRadius: 5),
                        ]
                      : null,
                ),
                child: done
                    ? const Icon(Icons.check, size: 15, color: Colors.white)
                    : Text(
                        '${displayIndex + 1}',
                        style: TextStyle(
                          color: active ? Colors.white : colors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                step.name.tr(),
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.45,
                  color: active
                      ? (dark ? colors.textPrimary : colors.fixedPrimary)
                      : colors.textSecondary,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
