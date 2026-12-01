import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routes/app_routes.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../cubit/login_cubit.dart';
import '../../cubit/login_state.dart';
import '../../data/login_repo.dart';
import '../widgets/login_header.dart';
import '../widgets/login_otp_form.dart';
import '../widgets/login_phone_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController(text: LoginRepo.demoPhone);

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listenWhen: (_, current) => current is LoginVerified,
      listener: (context, _) {
        FocusManager.instance.primaryFocus?.unfocus();
        Navigator.of(context).pushReplacementNamed(Routes.mainRoute);
      },
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType &&
          current is! LoginVerified,
      builder: (context, state) {
        final showCode = state is LoginCodeEntry;

        return PopScope<void>(
          canPop: !showCode,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && showCode) context.read<LoginCubit>().editPhone();
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
                      color: AppColors.ink,
                      fontSize: 14,
                    ),
                    child: CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        const SliverToBoxAdapter(child: LoginHeader()),
                        if (state is LoginCodeEntry)
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(26, 8, 26, 30),
                            sliver: SliverToBoxAdapter(
                              child: LoginOtpForm(challenge: state.challenge),
                            ),
                          )
                        else
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(26, 8, 26, 50),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  LoginPhoneForm(controller: _phone),
                                  const Spacer(),
                                  const SizedBox(height: 16),
                                  Text(
                                    'login_terms_notice'.tr(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
