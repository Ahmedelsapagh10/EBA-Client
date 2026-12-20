import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../login/presentation/widgets/login_form_controls.dart';
import '../../cubit/request_cubit.dart';
import '../../cubit/request_state.dart';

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
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        key: ValueKey(field),
        initialValue: state.value(field),
        decoration: InputDecoration(
          labelText: (phone ? 'login_mobile_number' : field).tr(),
          errorText: state.errors[field]?.tr(),
          errorMaxLines: 3,
        ),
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
    );
  }
}

class OrderChoice extends StatelessWidget {
  const OrderChoice(this.field, this.choices, {super.key});
  final String field;
  final List<String> choices;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          errorText: state.errors[field]?.tr(),
          contentPadding: const EdgeInsets.all(8),
        ),
        child: Wrap(
          spacing: 6,
          children: [
            for (final option in choices)
              ChoiceChip(
                showCheckmark: true,
                label: Text(option.tr()),
                selected: state.value(field) == option,
                onSelected: (_) => cubit.edit(field, option),
              ),
          ],
        ),
      ),
    );
  }
}

class PropertyForm extends StatelessWidget {
  const PropertyForm({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestCubit>();
    final state = context.watch<RequestCubit>().state;
    Widget dropdown(String key, List<String> options) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        key: ValueKey(key),
        isExpanded: true,
        initialValue: state.values[key],
        decoration: InputDecoration(
          labelText: key.tr(),
          errorText: state.errors[key]?.tr(),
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
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(state.package.tr()),
          trailing: TextButton(
            onPressed: () => cubit.back(packages: true),
            child: Text('edit'.tr()),
          ),
        ),
        for (final key in ['name', 'phone', 'email'])
          OrderField(key, key: ValueKey(key)),
        dropdown('city', state.catalog!.cities),
        Text('area'.tr()),
        const OrderChoice('area', ['small', 'large']),
        if (state.large) ...[
          const OrderField('size', key: ValueKey('size')),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: state.value('confirmed') == 'yes',
            title: Text('confirmed'.tr()),
            subtitle: state.errors['confirmed'] == null
                ? null
                : Text(
                    'required'.tr(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
            onChanged: (b) => cubit.edit('confirmed', b == true ? 'yes' : 'no'),
          ),
        ],
        dropdown('purpose', purposes),
        if (state.value('purpose') == 'other')
          const OrderField('reason', key: ValueKey('reason')),
        const OrderField('floors', key: ValueKey('floors')),
      ],
    );
  }
}
