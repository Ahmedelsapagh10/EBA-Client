import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../cubit/login_state.dart';

const loginFieldFill = Color(0xFFFAFBFD);

final loginDigitFormatters = [
  TextInputFormatter.withFunction(
    (_, value) => value.copyWith(
      text: value.text.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
        final digit = match[0]!.codeUnitAt(0);
        return (digit >= 0x06F0 ? digit - 0x06F0 : digit - 0x0660).toString();
      }),
    ),
  ),
  FilteringTextInputFormatter.digitsOnly,
];

class LoginAction extends StatelessWidget {
  const LoginAction({
    required this.text,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String text;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primary49],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary49.withValues(alpha: .25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 52),
          visualDensity: VisualDensity.standard,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            if (icon case final icon?) Icon(icon, size: 18),
            Flexible(child: Text(text, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

class LoginFormFeedback extends StatelessWidget {
  const LoginFormFeedback({
    required this.issue,
    this.centered = false,
    super.key,
  });

  final LoginIssue? issue;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final key = switch (issue) {
      LoginIssue.invalidPhone => 'login_invalid_phone',
      LoginIssue.unknownPhone => 'login_unknown_phone',
      LoginIssue.incompleteCode => 'verification_code_invalid',
      LoginIssue.incorrectCode => 'login_incorrect_code',
      null => null,
    };

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 18),
        child: key == null
            ? const SizedBox.shrink()
            : Semantics(
                liveRegion: true,
                child: Text(
                  key.tr(),
                  textAlign: centered ? TextAlign.center : TextAlign.start,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 12.5,
                  ),
                ),
              ),
      ),
    );
  }
}

class LoginDemoHint extends StatelessWidget {
  const LoginDemoHint({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFFEAF7F5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF0B7F74), fontSize: 12.5),
        ),
      ),
    );
  }
}
