import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../cubit/login_cubit.dart';
import '../../data/model/login_challenge.dart';
import 'login_form_controls.dart';

class LoginPhoneForm extends StatelessWidget {
  const LoginPhoneForm({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    void requestCode() =>
        context.read<LoginCubit>().requestCode(controller.text);

    final label = 'login_mobile_number'.tr();
    return LoginFormLayout(
      title: 'sign_in'.tr(),
      subtitle: 'login_phone_subtitle'.tr(),
      label: Text(label),
      field: Directionality(
        textDirection: TextDirection.ltr,
        child: CustomTextField(
          label: label,
          hint: '5X XXX XXXX',
          controller: controller,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => requestCode(),
          inputFormatters: [
            ...loginDigitFormatters,
            LengthLimitingTextInputFormatter(10),
          ],
          prefix: const _SaudiDialCode(),
        ),
      ),
      action: 'send_code'.tr(),
      onSubmit: requestCode,
      footer: Text(
        'login_terms_notice'.tr(),
        textAlign: TextAlign.center,
        style: loginCaptionStyle,
      ),
    );
  }
}

class _SaudiDialCode extends StatelessWidget {
  const _SaudiDialCode();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/login_saudi_flag.png',
            width: 23,
            height: 17,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 9),
          const Text(
            LoginChallenge.countryCode,
            style: TextStyle(
              color: AppColors.primary49,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 23, color: CustomTextField.border),
        ],
      ),
    );
  }
}
