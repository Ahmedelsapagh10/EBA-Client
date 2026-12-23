import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/assets_manager.dart';
import '../../../features/login/data/login_repo.dart';
import '../../../injector.dart';
import '../widgets/splash_footer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 3400);
  static const _entranceCurve = Cubic(.2, .8, .2, 1);
  late final AnimationController _timeline;

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: _duration,
      animationBehavior: AnimationBehavior.preserve,
    );
    _timeline.forward().whenComplete(_openNextScreen);
  }

  Future<void> _openNextScreen() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;

    final signedIn =
        serviceLocator.isRegistered<LoginRepo>() &&
        serviceLocator<LoginRepo>().signedIn;
    final nextRoute = signedIn
        ? Routes.mainRoute
        : preferences.getBool('onBoarding') == true
        ? Routes.loginRoute
        : Routes.onboardingPageScreenRoute;

    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  void dispose() {
    _timeline.dispose();
    super.dispose();
  }

  Animation<double> _phase(int start, int end, Curve curve) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const AlwaysStoppedAnimation(1.0);
    }
    return _timeline.drive(
      CurveTween(
        curve: Interval(
          start / _duration.inMilliseconds,
          end / _duration.inMilliseconds,
          curve: curve,
        ),
      ),
    );
  }

  Widget _reveal(Animation<double> phase, Widget child, {bool zoom = false}) {
    return FadeTransition(
      opacity: phase,
      child: AnimatedBuilder(
        animation: phase,
        child: child,
        builder: (context, child) {
          final remaining = 1 - phase.value;
          return Transform.translate(
            offset: Offset(0, (zoom ? 20 : 16) * remaining),
            child: zoom
                ? Transform.scale(scale: 1 - .15 * remaining, child: child)
                : child,
          );
        },
      ),
    );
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
        child: DefaultTextStyle(
          style: const TextStyle(
            fontFamily: AppStrings.ibmPlexSansArabicFontFamily,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;
              final artWidth = math.min(constraints.maxWidth, 430.0);
              final footerHeight = math.min(210.0, height * .34);
              final topSpace = math.max(
                MediaQuery.viewPaddingOf(context).top + 8,
                ((height - 480) * .27).clamp(12.0, 92.0),
              );
              final compact = height < 650;

              return ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      bottom: footerHeight,
                      child: Column(
                        children: [
                          SizedBox(height: topSpace + 7),
                          _reveal(
                            _phase(200, 1000, Curves.ease),
                            Image.asset(
                              'assets/images/cpv_wordmark.png',
                              width: math.min(196, artWidth * .65),
                              semanticLabel: 'CPV ARABIA',
                            ),
                          ),
                          const SizedBox(height: 10),
                          _reveal(
                            _phase(400, 1200, Curves.ease),
                            const Text(
                              'E · B · A',
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: AppColors.secondPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4,
                              ),
                            ),
                          ),
                          SizedBox(height: compact ? 14 : 30),
                          Flexible(
                            child: _reveal(
                              _phase(300, 1700, _entranceCurve),
                              SizedBox(
                                width: artWidth,
                                height: artWidth * 1.18 * 506 / 720,
                                child: OverflowBox(
                                  minWidth: artWidth * 1.18,
                                  maxWidth: artWidth * 1.18,
                                  child: Image.asset(
                                    ImageAssets.onboardingImage1,
                                    fit: BoxFit.contain,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                              ),
                              zoom: true,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _reveal(
                            _phase(800, 1600, Curves.ease),
                            Text(
                              'splash_title'.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.primary49,
                                fontWeight: FontWeight.w700,
                                fontSize: compact ? 21 : 24,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          _reveal(
                            _phase(1000, 1800, Curves.ease),
                            Text(
                              'splash_subtitle'.tr(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: footerHeight,
                      child: SlideTransition(
                        position: _phase(500, 1400, _entranceCurve).drive(
                          Tween(begin: const Offset(0, 1), end: Offset.zero),
                        ),
                        child: SplashFooter(
                          progress: _phase(800, 3200, Curves.ease),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
