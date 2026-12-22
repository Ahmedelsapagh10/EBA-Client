import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_fonts.dart';
import 'recovery_input_decoration.dart';

class RecoveryContactFields extends StatelessWidget {
  const RecoveryContactFields({
    required this.emailController,
    required this.phoneController,
    required this.isPhoneNumber,
    required this.isLoading,
    required this.onModeChanged,
    super.key,
  });

  final TextEditingController emailController, phoneController;
  final bool isPhoneNumber, isLoading;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final primaryTextColor = colors.textPrimary;
    final textColor = colors.black;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (phone, label) in [
              (false, 'email'.tr()),
              (true, 'Phone Number'),
            ])
              Expanded(
                child: GestureDetector(
                  onTap: () => onModeChanged(phone),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2,
                          color: isPhoneNumber == phone
                              ? AppColors.primary
                              : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: getBoldStyle(
                          fontSize: 13,
                          color: isPhoneNumber == phone
                              ? AppColors.primary
                              : AppColors.greya8,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),

        if (!isPhoneNumber) ...[
          Text(
            "email".tr(),
            style: getBoldStyle(fontSize: 13.0, color: primaryTextColor),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: emailController,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(fontSize: 14, color: textColor),
            decoration: recoveryInputDecoration(
              context,
              hint: "enter_email".tr(),
              icon: Icons.email_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "email_required".tr();
              }
              final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
              if (!regex.hasMatch(value.trim())) {
                return "email_invalid".tr();
              }
              return null;
            },
          ),
        ] else ...[
          Text(
            "Phone Number",
            style: getBoldStyle(fontSize: 13.0, color: primaryTextColor),
          ),
          const SizedBox(height: 6),
          IntlPhoneField(
            controller: phoneController,
            enabled: !isLoading,
            keyboardType: TextInputType.phone,
            style: TextStyle(fontSize: 14, color: textColor),
            dropdownTextStyle: TextStyle(fontSize: 14, color: textColor),
            initialCountryCode: 'EG',
            disableLengthCheck: true,
            decoration: recoveryInputDecoration(
              context,
              hint: "Enter your phone number",
            ),
            validator: (phone) {
              if (phone == null || phone.number.trim().isEmpty) {
                return "Phone number is required";
              }
              final number = phone.number.trim();
              if (phone.countryISOCode == 'EG') {
                final hasLeadingZero = number.startsWith('0');
                final checkNumber = hasLeadingZero ? number : '0$number';
                final validPrefixes = ['010', '011', '012', '015'];
                bool isValidPrefix = false;
                for (var prefix in validPrefixes) {
                  if (checkNumber.startsWith(prefix)) {
                    isValidPrefix = true;
                    break;
                  }
                }
                if (!isValidPrefix) {
                  return "Number must start with 010, 011, 012, or 015";
                }
                final expectedLength = hasLeadingZero ? 11 : 10;
                if (number.length != expectedLength) {
                  return "Egypt phone number must be $expectedLength digits";
                }
              } else {
                if (number.length < 7 || number.length > 15) {
                  return "Invalid phone number length";
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Text(
            'recovery_email_only'.tr(),
            style: getRegularStyle(fontSize: 13, color: primaryTextColor),
          ),
        ],
      ],
    );
  }
}
