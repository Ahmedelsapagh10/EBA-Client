import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../data/model/login_challenge.dart';
import 'login_form_controls.dart';

class LoginCodeField extends StatelessWidget {
  const LoginCodeField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, bounds) {
          const gap = 13.0;
          const length = LoginChallenge.codeLength;
          final theme = PinTheme(
            width: (bounds.maxWidth - (length - 1) * gap) / length,
            height: 57,
            textStyle: const TextStyle(
              fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.primary49,
            ),
            decoration: BoxDecoration(
              color: CustomTextField.fill,
              borderRadius: CustomTextField.radius,
              border: Border.all(color: CustomTextField.border, width: 1.3),
            ),
          );

          return Semantics(
            label: 'verification_code'.tr(),
            child: Pinput(
              length: length,
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: loginDigitFormatters,
              closeKeyboardWhenCompleted: false,
              onCompleted: (_) => onCompleted(),
              separatorBuilder: (_) => const SizedBox(width: gap),
              cursor: Container(
                width: 2,
                height: 23,
                color: CustomTextField.focus,
              ),
              defaultPinTheme: theme,
              focusedPinTheme: theme.copyWith(
                decoration: theme.decoration!.copyWith(
                  color: Colors.white,
                  border: Border.all(color: CustomTextField.focus, width: 1.7),
                  boxShadow: const [
                    BoxShadow(color: Color(0x150da193), spreadRadius: 3),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
