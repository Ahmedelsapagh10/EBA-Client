import 'package:flutter/material.dart';

import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_fonts.dart';

class RecoveryFormCard extends StatelessWidget {
  const RecoveryFormCard({
    required this.formKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.isLoading,
    required this.onSubmit,
    required this.fields,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final IconData icon;
  final String title, subtitle, submitLabel;
  final bool isLoading;
  final VoidCallback onSubmit;
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDesktop = MediaQuery.sizeOf(context).width > 600;
    final cardBg = colors.surface;
    final cardBorder = colors.borderColor;
    final primaryTextColor = colors.textPrimary;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 400.0 : double.infinity,
          ),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Icon(icon, size: 40, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 20),

                Center(
                  child: Text(
                    title,
                    style: getBoldStyle(
                      fontSize: 22.0,
                      color: primaryTextColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    subtitle,
                    style: getRegularStyle(
                      fontSize: 13.0,
                      color: AppColors.greya8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 28),

                ...fields,
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primary.withValues(
                        alpha: 0.6,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            submitLabel,
                            style: getBoldStyle(
                              fontSize: 14.0,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
