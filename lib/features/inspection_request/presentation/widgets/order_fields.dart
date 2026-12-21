import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../login/presentation/widgets/login_form_controls.dart';
import '../../cubit/request_cubit.dart';
import 'order_form_style.dart';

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
          decoration: orderFieldDecoration(context, hint, state.errors[field]),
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
