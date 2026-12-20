import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../cubit/login_cubit.dart';
import '../../cubit/login_state.dart';
import '../../data/model/login_challenge.dart';
import 'login_code_field.dart';
import 'login_form_controls.dart';

class LoginOtpForm extends StatefulWidget {
  const LoginOtpForm({required this.challenge, super.key});

  final LoginChallenge challenge;

  @override
  State<LoginOtpForm> createState() => _LoginOtpFormState();
}

class _LoginOtpFormState extends State<LoginOtpForm> {
  final _code = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    final code = _code.text;
    final cubit = context.read<LoginCubit>();
    if (cubit.state.busy) return;
    final verified = await cubit.verifyCode(code);
    if (!mounted || _code.text != code) return;
    if (!verified && code.length == LoginChallenge.codeLength) {
      _code.clear();
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoginFormLayout(
      title: 'verification_code'.tr(),
      subtitle: 'login_code_subtitle'.tr(),
      label: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              widget.challenge.displayNumber,
              textDirection: TextDirection.ltr,
            ),
            CustomTextButton(
              key: const Key('login_edit_phone'),
              title: 'login_edit_phone'.tr(),
              onTap: context.read<LoginCubit>().editPhone,
            ),
          ],
        ),
      ),
      field: LoginCodeField(
        controller: _code,
        focusNode: _focus,
        onCompleted: _verifyCode,
      ),
      action: 'login_verify_and_sign_in'.tr(),
      onSubmit: _verifyCode,
      footer: BlocSelector<LoginCubit, LoginState, int>(
        selector: (state) => state is LoginCodeEntry ? state.resendSeconds : 0,
        builder: (context, seconds) {
          if (seconds == 0) {
            return CustomTextButton(
              key: const Key('login_resend_code'),
              title: 'resend_code'.tr(),
              onTap: () {
                _code.clear();
                context.read<LoginCubit>().resendCode();
                _focus.requestFocus();
              },
            );
          }

          final time = '00:${seconds.toString().padLeft(2, '0')}';
          return Text.rich(
            TextSpan(
              children: [
                TextSpan(text: "${'login_resend_countdown'.tr()}  "),
                TextSpan(
                  text: '\u2066$time\u2069',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary49,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: loginCaptionStyle,
          );
        },
      ),
    );
  }
}
