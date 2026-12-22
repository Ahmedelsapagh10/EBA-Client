import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routes/app_routes.dart';
import '../../cubit/login_cubit.dart';
import '../../cubit/login_state.dart';
import '../widgets/login_header.dart';
import '../widgets/login_otp_form.dart';
import '../widgets/login_phone_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();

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
          ((previous is LoginCodeEntry) != (current is LoginCodeEntry) ||
              previous.busy != current.busy) &&
          current is! LoginVerified,
      builder: (context, state) {
        final showCode = state is LoginCodeEntry;
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

        return PopScope<void>(
          canPop: !showCode,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && showCode) context.read<LoginCubit>().editPhone();
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: AbsorbPointer(
              absorbing: state.busy,
              child: SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: LayoutBuilder(
                      builder: (context, bounds) {
                        final compact =
                            bounds.maxHeight < 400 ||
                            (keyboardOpen && bounds.maxHeight < 720);
                        final margin = bounds.maxWidth < 340 ? 18.0 : 26.0;
                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LoginHeader(compact: compact),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  margin,
                                  compact ? 12 : 32,
                                  margin,
                                  24,
                                ),
                                child: state is LoginCodeEntry
                                    ? LoginOtpForm(challenge: state.challenge)
                                    : LoginPhoneForm(controller: _phone),
                              ),
                            ],
                          ),
                        );
                      },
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
