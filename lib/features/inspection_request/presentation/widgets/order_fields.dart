import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../login/presentation/widgets/login_form_controls.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';
import 'order_choice.dart';

Color requestTitleColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? ThemeHelper.colorsOf(context).textPrimary
    : AppColors.primary49;

class OrderLabel extends StatelessWidget {
  const OrderLabel(this.label, {this.heading = false, super.key});
  final String label;
  final bool heading;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: TextStyle(
      color: requestTitleColor(context),
      fontSize: heading ? 17 : 13,
      fontWeight: heading ? FontWeight.w700 : FontWeight.w600,
    ),
  );
}

InputDecoration _decoration(BuildContext context, String hint, String? error) {
  final colors = ThemeHelper.colorsOf(context);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
      fontSize: 14.5,
    ),
    errorText: error?.tr(),
    errorMaxLines: 3,
    constraints: const BoxConstraints(minHeight: 46),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    fillColor: Theme.of(context).brightness == Brightness.dark
        ? colors.background
        : const Color(0xfff7f8fa),
    enabledBorder: border(colors.borderColor),
    focusedBorder: border(AppColors.primary),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error),
  );
}

class OrderField extends StatelessWidget {
  const OrderField(this.field, {super.key});
  final String field;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    final numbers = [
      'floors',
      'size',
      'national_id',
      'vat',
      'postal',
    ].contains(field);
    final phone = field == 'phone';
    final leftToRight = phone || field == 'email' || field == 'national_id';
    final label = (phone ? 'request_phone' : field).tr();
    final hint = switch (field) {
      'phone' => '05XXXXXXXX',
      'email' => 'example@email.com',
      'national_id' => 'request_id_hint'.tr(),
      _ => 'request_enter'.tr(args: [label]),
    };

    return Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderLabel(label),
        TextFormField(
          key: ValueKey(field),
          initialValue: state.value(field),
          textDirection: leftToRight ? TextDirection.ltr : null,
          textAlign: leftToRight ? TextAlign.left : TextAlign.start,
          style: const TextStyle(fontSize: 14.5),
          decoration: _decoration(context, hint, state.errors[field]),
          onChanged: (value) => cubit.edit(field, value),
          keyboardType: numbers
              ? TextInputType.number
              : phone
              ? TextInputType.phone
              : field == 'email'
              ? TextInputType.emailAddress
              : TextInputType.text,
          inputFormatters: [
            if (numbers || phone) loginDigitFormatters.first,
            if (numbers) FilteringTextInputFormatter.digitsOnly,
            if (field == 'national_id') LengthLimitingTextInputFormatter(10),
            if (field == 'size') LengthLimitingTextInputFormatter(9),
          ],
        ),
      ],
    );
  }
}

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
          decoration: _decoration(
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
