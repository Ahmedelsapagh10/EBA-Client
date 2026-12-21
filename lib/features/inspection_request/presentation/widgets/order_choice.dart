import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/request_cubit.dart';

class OrderChoice extends StatelessWidget {
  const OrderChoice(this.field, this.choices, {required this.label, super.key});
  final String field, label;
  final List<String> choices;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    final colors = ThemeHelper.colorsOf(context);
    final payment = field == 'payment';
    final buttons = [
      for (final option in choices)
        _ChoiceButton(
          option: option,
          selected: state.value(field) == option,
          onTap: () => cubit.edit(field, option),
        ),
    ];
    return Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label.tr(),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).brightness == Brightness.dark
                ? colors.textPrimary
                : AppColors.primary49,
          ),
        ),
        if (payment)
          Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: buttons,
          )
        else
          IntrinsicHeight(
            child: Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final button in buttons) Expanded(child: button)],
            ),
          ),
        if (state.errors[field] case final String error)
          Text(error.tr(), style: TextStyle(color: colors.error, fontSize: 12)),
      ],
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final String option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = colors.secondary;
    final radius = BorderRadius.circular(12);
    final label = option.tr();
    final brand = switch (option) {
      'card' => (
        'mada · VISA · Pay',
        dark ? AppColors.brandLight : AppColors.primary,
      ),
      'stc' => (
        'stc bank',
        dark ? const Color(0xffd6b5ff) : const Color(0xff4f008c),
      ),
      'sadad' => (
        'SADAD',
        dark ? const Color(0xff78ded2) : const Color(0xff0b7f74),
      ),
      _ => null,
    };
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected
            ? Color.alphaBlend(accent.withValues(alpha: .05), colors.surface)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? accent : colors.borderColor),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              spacing: 8,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? accent : const Color(0xffc3cedd),
                      width: selected ? 5 : 2,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(label, style: const TextStyle(fontSize: 14)),
                ),
                if (brand != null && label != brand.$1)
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          brand.$1,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: brand.$2,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
