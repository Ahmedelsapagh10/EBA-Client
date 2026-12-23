import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../cubit/login_cubit.dart';
import '../../cubit/login_state.dart';
import '../../data/model/login_challenge.dart';

String normalizeAsciiDigits(String input) =>
    input.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
      final digit = match[0]!.codeUnitAt(0);
      return (digit >= 0x06F0 ? digit - 0x06F0 : digit - 0x0660).toString();
    });

final loginDigitFormatters = [
  TextInputFormatter.withFunction(
    (_, value) => value.copyWith(text: normalizeAsciiDigits(value.text)),
  ),
  FilteringTextInputFormatter.digitsOnly,
];

final loginPhoneInputFormatters = [
  ...loginDigitFormatters,
  TextInputFormatter.withFunction((_, value) {
    final stripped = value.text.replaceFirst(RegExp(r'^0+'), '');
    if (stripped == value.text) return value;
    final removed = value.text.length - stripped.length;
    final offset = (value.selection.baseOffset - removed).clamp(
      0,
      stripped.length,
    );
    return value.copyWith(
      text: stripped,
      selection: TextSelection.collapsed(offset: offset),
    );
  }),
  LengthLimitingTextInputFormatter(LoginChallenge.phoneLength),
];

const loginCaptionStyle = TextStyle(
  fontSize: 13,
  color: Color(0xff586881),
  height: 24 / 13,
);

class LoginFormLayout extends StatelessWidget {
  const LoginFormLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.label,
    required this.field,
    required this.action,
    required this.onSubmit,
    required this.footer,
  });

  final String title, subtitle, action;
  final Widget label, field, footer;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final busy = context.select((LoginCubit cubit) => cubit.state.busy);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 29,
            height: 42 / 29,
            fontWeight: FontWeight.w700,
            color: AppColors.primary49,
          ),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 15,
              height: 25 / 15,
              color: Color(0xff53647c),
            ),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                fontSize: 15,
                height: 24 / 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primary49,
              ),
              child: label,
            ),
          ),
        ),
        field,
        const _LoginFeedback(),
        const SizedBox(height: 22),
        CustomButton(
          title: action,
          onTap: onSubmit,
          isLoading: busy,
          minimumHeight: 56,
          borderRadius: 14,
          backgroundColor: AppColors.primary49,
          trailingIcon: Icons.arrow_forward_rounded,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 9),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(child: footer),
        ),
      ],
    );
  }
}

class _LoginFeedback extends StatelessWidget {
  const _LoginFeedback();

  @override
  Widget build(BuildContext context) {
    final issue = context.select(
      (LoginCubit cubit) => switch (cubit.state) {
        LoginPhoneEntry(:final issue) => issue,
        LoginCodeEntry(:final issue) => issue,
        LoginVerified() => null,
      },
    );
    final key = switch (issue) {
      LoginIssue.unavailable => 'service_unavailable',
      LoginIssue.invalidPhone => 'login_invalid_phone',
      LoginIssue.unknownPhone => 'login_unknown_phone',
      LoginIssue.incompleteCode => 'verification_code_invalid',
      LoginIssue.incorrectCode => 'login_incorrect_code',
      null => null,
    };

    if (key == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        liveRegion: true,
        child: Text(
          key.tr(),
          style: const TextStyle(color: AppColors.error, fontSize: 13),
        ),
      ),
    );
  }
}
