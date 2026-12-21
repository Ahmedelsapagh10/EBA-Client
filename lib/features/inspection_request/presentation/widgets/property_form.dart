import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import 'order_choice.dart';
import 'order_fields.dart';
import 'order_form_style.dart';

class PropertyForm extends StatelessWidget {
  const PropertyForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    final colors = ThemeHelper.colorsOf(context);
    final package =
        (state.package == 'custom' ? 'custom_package' : state.package).tr();

    Widget dropdown(String key, List<String> options) => Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderLabel(key.tr()),
        DropdownButtonFormField<String>(
          key: ValueKey(key),
          isExpanded: true,
          initialValue: state.values[key],
          decoration: orderFieldDecoration(
            context,
            'request_choose_$key'.tr(),
            state.errors[key],
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14.5,
            color: colors.textPrimary,
          ),
          items: [
            for (final item in options)
              DropdownMenuItem(
                value: item,
                child: Text(key == 'city' ? item : item.tr()),
              ),
          ],
          onChanged: (v) {
            if (v != null) cubit.edit(key, v);
          },
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OrderLabel('request_details_title'.tr(), heading: true),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  'request_selected_package'.tr(args: [package]),
                  style: TextStyle(color: colors.textSecondary, fontSize: 13.5),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => cubit.back(packages: true),
                  child: Text(
                    'edit'.tr(),
                    style: const TextStyle(
                      fontSize: 13,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        for (final key in ['name', 'phone', 'email'])
          OrderField(key, key: ValueKey(key)),
        dropdown('city', state.catalog!.cities),
        const OrderChoice('area', [
          'small',
          'large',
        ], label: 'request_area_question'),
        if (state.large) ...[
          const OrderField('size', key: ValueKey('size')),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: colors.secondary,
            value: state.value('confirmed') == 'yes',
            title: Text(
              'confirmed'.tr(),
              style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
            ),
            subtitle: state.errors['confirmed'] == null
                ? null
                : Text('required'.tr(), style: TextStyle(color: colors.error)),
            onChanged: (b) => cubit.edit('confirmed', b == true ? 'yes' : 'no'),
          ),
        ],
        dropdown('purpose', purposes),
        const OrderField('floors', key: ValueKey('floors')),
        if (state.value('purpose') == 'other')
          const OrderField('reason', key: ValueKey('reason')),
      ],
    );
  }
}
