import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';

class OnBoarding1 extends StatelessWidget {
  const OnBoarding1({super.key});
  @override
  Widget build(BuildContext context) =>
      const OnboardingPageContent(page: 'one');
}

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({required this.page, super.key});
  final String page;

  @override
  Widget build(BuildContext context) {
    final arabic = context.locale.languageCode == 'ar';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'onboarding_${page}_title'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xff0b1d3d),
                fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
                fontWeight: FontWeight.bold,
                fontSize: arabic ? 32 : 26,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'onboarding_${page}_description'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primary49,
                fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
                fontSize: 19,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
