import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eba_client/config/themes/theme_helper.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/core/utils/app_colors.dart';
import 'package:eba_client/core/utils/app_fonts.dart';
import 'package:eba_client/features/forget_password/data/model/forget_password_model.dart';
import '../cubit/forget_password_cubit.dart';
import '../cubit/forget_password_state.dart';
import '../widget/recovery_form_card.dart';
import '../widget/recovery_input_decoration.dart';

class ForgotPasswordResetScreen extends StatefulWidget {
  const ForgotPasswordResetScreen({super.key});

  @override
  State<ForgotPasswordResetScreen> createState() =>
      _ForgotPasswordResetScreenState();
}

class _ForgotPasswordResetScreenState extends State<ForgotPasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit(String email, String code) {
    if (_formKey.currentState!.validate()) {
      context.read<ForgetPasswordCubit>().resetPassword(
        email,
        code,
        _passwordController.text,
        _confirmPasswordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as ForgotPasswordResetArgs;
    final email = args.email;
    final code = args.code;

    final colors = ThemeHelper.colorsOf(context);
    final scaffoldBg = colors.background2;
    final primaryTextColor = colors.textPrimary;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: primaryTextColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<ForgetPasswordCubit, ForgetPasswordState>(
          listener: (context, state) {
            if (state is ForgetPasswordSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('password_reset_success'.tr()),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.success59,
                ),
              );
              // Clean Cubit State
              context.read<ForgetPasswordCubit>().reset();
              // Navigate back to Login Screen cleanly
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.loginRoute,
                (route) => false,
              );
            } else if (state is ForgetPasswordError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message.tr()),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is ForgetPasswordLoading;

            return RecoveryFormCard(
              formKey: _formKey,
              icon: Icons.verified_user_outlined,
              title: 'reset_password_title'.tr(),
              subtitle: 'reset_password_subtitle'.tr(),
              submitLabel: 'reset_password_button'.tr(),
              isLoading: isLoading,
              onSubmit: () => _submit(email, code),
              fields: [
                Text(
                  "new_password".tr(),
                  style: getBoldStyle(fontSize: 13.0, color: primaryTextColor),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  enabled: !isLoading,
                  obscureText: _obscurePassword,
                  style: TextStyle(fontSize: 14, color: colors.black),
                  decoration: recoveryInputDecoration(
                    context,
                    hint: 'enter_new_password'.tr(),
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: AppColors.greya8,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "password_required".tr();
                    }
                    if (value.length < 4) {
                      return "password_min_length".tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  "confirm_password".tr(),
                  style: getBoldStyle(fontSize: 13.0, color: primaryTextColor),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _confirmPasswordController,
                  enabled: !isLoading,
                  obscureText: _obscureConfirmPassword,
                  style: TextStyle(fontSize: 14, color: colors.black),
                  decoration: recoveryInputDecoration(
                    context,
                    hint: 'enter_confirm_password'.tr(),
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: AppColors.greya8,
                      ),
                      onPressed: () => setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "password_required".tr();
                    }
                    if (value != _passwordController.text) {
                      return "passwords_do_not_match".tr();
                    }
                    return null;
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
