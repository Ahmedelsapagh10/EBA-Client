import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import 'order_summary.dart' show formatOrderAmount;

class CustomPackage extends StatelessWidget {
  const CustomPackage({required this.state, super.key});

  final RequestState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selected = state.package == 'custom';
    final radius = BorderRadius.circular(14);
    final content = Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(
                Icons.add,
                size: 18,
                color: DefaultTextStyle.of(context).style.color,
              ),
              Expanded(
                child: Text(
                  'custom'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 288),
            child: Text(
              'custom_description'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(
          checked: selected,
          inMutuallyExclusiveGroup: true,
          child: Ink(
            decoration: BoxDecoration(
              color: selected
                  ? Color.alphaBlend(
                      colors.secondary.withValues(alpha: 0.04),
                      colors.surface,
                    )
                  : dark
                  ? colors.background
                  : const Color(0xfff7f9fc),
              borderRadius: radius,
              border: selected ? Border.all(color: colors.secondary) : null,
            ),
            child: InkWell(
              onTap: () => cubit.edit('package', 'custom'),
              borderRadius: radius,
              child: selected
                  ? content
                  : DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                        radius: const Radius.circular(14),
                        dashPattern: const [3, 2],
                        padding: EdgeInsets.zero,
                        color: const Color(0xff9fb5d8),
                      ),
                      child: content,
                    ),
            ),
          ),
        ),
        if (selected)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: colors.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final extra in [false, true]) ...[
                  if (state.catalog!.services
                      .where((s) => s.extra == extra)
                      .isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        (extra ? 'extras' : 'inspection_services').tr(),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    for (final service in state.catalog!.services.where(
                      (s) => s.extra == extra,
                    )) ...[
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: colors.secondary,
                        checkboxShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        side: const BorderSide(
                          color: Color(0xffc3cedd),
                          width: 2,
                        ),
                        value: state.custom.contains(service.key),
                        title: Text(
                          service.localizedName(context.locale.languageCode) ??
                              service.key.tr(),
                          style: const TextStyle(fontSize: 13.5),
                        ),
                        subtitle: service.isVisual && state.visualLocked
                            ? Text(
                                'visual_required_note'.tr(),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: colors.secondary,
                                ),
                              )
                            : null,
                        secondary: Text(
                          '${service.riyals} ${'riyal'.tr()}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onChanged: service.isVisual && state.visualLocked
                            ? null
                            : (_) => cubit.toggle(service.key),
                      ),
                      Divider(height: 1, color: colors.borderColor),
                    ],
                  ],
                ],
                const SizedBox(height: 10),
                Text(
                  'selected_services'.tr(
                    args: [
                      state.included.length.toString(),
                      formatOrderAmount(state.quote.base),
                    ],
                  ),
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
