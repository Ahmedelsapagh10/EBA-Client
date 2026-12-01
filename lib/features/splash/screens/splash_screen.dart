import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/assets_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 3400), _openNextScreen);
  }

  Future<void> _openNextScreen() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      preferences.getBool('onBoarding') == true
          ? Routes.loginRoute
          : Routes.onboardingPageScreenRoute,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, AppColors.splashBackground],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          ImageAssets.wordmark,
                          width: 224,
                          semanticLabel: 'CPV ARABIA · EBA',
                        ),
                        const SizedBox(height: 16),
                        Image.asset(
                          ImageAssets.onboardingImage1,
                          height: constraints.maxHeight * .32,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'splash_title'.tr(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.primary49,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                        Text(
                          'splash_subtitle'.tr(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: 24),
                        const SizedBox(
                          width: 96,
                          child: LinearProgressIndicator(
                            color: AppColors.secondPrimary,
                            backgroundColor: AppColors.brandLight,
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
