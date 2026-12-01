import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../cubit/login_cubit.dart';
import '../../cubit/login_state.dart';
import '../../data/login_repo.dart';
import '../../data/model/login_challenge.dart';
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

  void _verifyCode() {
    final code = _code.text;
    final verified = context.read<LoginCubit>().verifyCode(code);
    if (!verified && code.length == LoginChallenge.codeLength) {
      _code.clear();
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: IconButton(
            key: const Key('login_edit_phone'),
            tooltip: 'login_edit_phone'.tr(),
            onPressed: context.read<LoginCubit>().editPhone,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(40),
              foregroundColor: AppColors.primary49,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_right
                  : Icons.chevron_left,
              textDirection: TextDirection.ltr,
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'verification_code'.tr(),
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: AppColors.primary49,
          ),
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${'login_code_subtitle'.tr()} '),
              TextSpan(
                text: '\u2066${widget.challenge.displayNumber}\u2069',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13.5,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 30),
        Directionality(
          textDirection: TextDirection.ltr,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              const length = LoginChallenge.codeLength;
              final cellWidth = math.min(
                58.0,
                (constraints.maxWidth - gap * (length - 1)) / length,
              );
              final theme = PinTheme(
                width: cellWidth,
                height: 62,
                textStyle: const TextStyle(
                  fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary49,
                ),
                decoration: BoxDecoration(
                  color: loginFieldFill,
                  border: Border.all(color: AppColors.border, width: 1.5),
                  borderRadius: BorderRadius.circular(14),
                ),
              );

              return Semantics(
                label: 'verification_code'.tr(),
                child: Pinput(
                  length: length,
                  controller: _code,
                  focusNode: _focus,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: loginDigitFormatters,
                  closeKeyboardWhenCompleted: false,
                  separatorBuilder: (_) => const SizedBox(width: gap),
                  onCompleted: (_) => _verifyCode(),
                  defaultPinTheme: theme,
                  focusedPinTheme: theme.copyWith(
                    decoration: theme.decoration!.copyWith(
                      color: Colors.white,
                      border: Border.all(color: AppColors.primary, width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Color(0x1A31538E), spreadRadius: 4),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        BlocSelector<LoginCubit, LoginState, LoginIssue?>(
          selector: (state) => state is LoginCodeEntry ? state.issue : null,
          builder: (_, issue) =>
              LoginFormFeedback(issue: issue, centered: true),
        ),
        const SizedBox(height: 16),
        LoginAction(
          text: 'login_verify_and_sign_in'.tr(),
          onPressed: _verifyCode,
        ),
        const SizedBox(height: 12),
        LoginDemoHint(text: 'login_demo_code'.tr(args: [LoginRepo.demoCode])),
        const SizedBox(height: 14),
        BlocSelector<LoginCubit, LoginState, int>(
          selector: (state) =>
              state is LoginCodeEntry ? state.resendSeconds : 0,
          builder: (context, seconds) {
            if (seconds == 0) {
              return Center(
                child: TextButton(
                  key: const Key('login_resend_code'),
                  onPressed: () {
                    _code.clear();
                    context.read<LoginCubit>().resendCode();
                    _focus.requestFocus();
                  },
                  child: Text('resend_code'.tr()),
                ),
              );
            }

            final time = '0:${seconds.toString().padLeft(2, '0')}';
            return Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${'login_resend_countdown'.tr()} '),
                  TextSpan(
                    text: '\u2066$time\u2069',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            );
          },
        ),
      ],
    );
  }
}
