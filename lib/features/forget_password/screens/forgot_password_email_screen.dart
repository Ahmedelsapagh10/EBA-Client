import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eba_client/config/themes/theme_helper.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/core/utils/app_colors.dart';
import '../cubit/forget_password_cubit.dart';
import '../cubit/forget_password_state.dart';
import '../widget/recovery_form_card.dart';
import '../widget/recovery_contact_fields.dart';

class ForgotPasswordEmailScreen extends StatefulWidget {
  const ForgotPasswordEmailScreen({super.key});

  @override
  State<ForgotPasswordEmailScreen> createState() =>
      _ForgotPasswordEmailScreenState();
}

class _ForgotPasswordEmailScreenState extends State<ForgotPasswordEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _completePhoneNumber = '';
  bool _isPhoneNumber = false; // Control flag for phone number mode

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final value = _isPhoneNumber
          ? _completePhoneNumber.trim()
          : _emailController.text.trim();
      context.read<ForgetPasswordCubit>().sendCode(value);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            if (state is ForgetPasswordCodeSent) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('reset_link_sent'.tr()),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.success59,
                ),
              );
              Navigator.pushNamed(
                context,
                Routes.forgotPasswordOtpRoute,
                arguments: state.email,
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
              icon: Icons.lock_reset_rounded,
              title: 'forgot_password_title'.tr(),
              subtitle: 'forgot_password_subtitle'.tr(),
              submitLabel: 'send_code'.tr(),
              isLoading: isLoading,
              onSubmit: _submit,
              fields: [
                RecoveryContactFields(
                  emailController: _emailController,
                  phoneController: _phoneController,
                  isPhoneNumber: _isPhoneNumber,
                  isLoading: isLoading,
                  onModeChanged: (phone) =>
                      setState(() => _isPhoneNumber = phone),
                  onPhoneChanged: (phone) => _completePhoneNumber = phone,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
