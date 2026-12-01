import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../cubit/login_cubit.dart';
import '../../cubit/login_state.dart';
import '../../data/login_repo.dart';
import '../../data/model/login_challenge.dart';
import 'login_form_controls.dart';

class LoginPhoneForm extends StatelessWidget {
  const LoginPhoneForm({required this.controller, super.key});

  final TextEditingController controller;

  void _requestCode(BuildContext context) {
    context.read<LoginCubit>().requestCode(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.border, width: 1.5),
      borderRadius: BorderRadius.all(Radius.circular(14)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'sign_in'.tr(),
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: AppColors.primary49,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'login_phone_subtitle'.tr(),
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13.5,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          label: 'login_mobile_number'.tr(),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.go,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            textAlignVertical: TextAlignVertical.center,
            onSubmitted: (_) => _requestCode(context),
            inputFormatters: [
              ...loginDigitFormatters,
              LengthLimitingTextInputFormatter(10),
            ],
            style: const TextStyle(
              fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
              color: AppColors.ink,
            ),
            decoration: InputDecoration(
              constraints: const BoxConstraints(minHeight: 54),
              filled: true,
              fillColor: loginFieldFill,
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              hintText: '5X XXX XXXX',
              hintTextDirection: TextDirection.ltr,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              prefixIconConstraints: const BoxConstraints(minHeight: 42),
              prefixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      textDirection: TextDirection.ltr,
                      spacing: 6,
                      children: [
                        Image.asset(
                          'assets/images/login_saudi_flag.png',
                          width: 18,
                          excludeFromSemantics: true,
                        ),
                        const Text(
                          LoginChallenge.countryCode,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: AppColors.primary49,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Container(width: 1, height: 20, color: AppColors.border),
                  ],
                ),
              ),
            ),
          ),
        ),
        BlocSelector<LoginCubit, LoginState, LoginIssue?>(
          selector: (state) => state is LoginPhoneEntry ? state.issue : null,
          builder: (_, issue) => LoginFormFeedback(issue: issue),
        ),
        const SizedBox(height: 16),
        LoginAction(
          text: 'send_code'.tr(),
          icon: Icons.phone_outlined,
          onPressed: () => _requestCode(context),
        ),
        const SizedBox(height: 12),
        LoginDemoHint(text: 'login_demo_phone'.tr(args: [LoginRepo.demoPhone])),
      ],
    );
  }
}
