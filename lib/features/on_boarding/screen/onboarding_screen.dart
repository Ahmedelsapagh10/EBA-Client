import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../config/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/assets_manager.dart';
import '../../../core/utils/app_strings.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/villa_stage.dart';
import 'onboarding1.dart';
import 'onboarding2.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});
  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  bool _finishing = false;
  Future<void> _finishOnboarding() async {
    if (_finishing) return;
    _finishing = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      if (await preferences.setBool('onBoarding', true)) {
        if (mounted) Navigator.pushReplacementNamed(context, Routes.loginRoute);
        return;
      }
    } on PlatformException catch (e) {
      debugPrint('Unable to save onboarding preference (${e.code})');
    }

    _finishing = false;
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('action_error'.tr())));
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(),
    child: Scaffold(
      backgroundColor: const Color(0xfff1f7fe),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.18),
            radius: .85,
            colors: [Colors.white, Color(0xffe9f3ff), Color(0xfff8fbff)],
          ),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: BlocConsumer<OnboardingCubit, OnboardingState>(
                listener: (context, state) {},
                builder: (context, state) {
                  final cubit = context.read<OnboardingCubit>();
                  final reduce = MediaQuery.disableAnimationsOf(context);
                  void go(int index) => cubit.goTo(index, reduceMotion: reduce);
                  final rtl = Directionality.of(context) == TextDirection.rtl;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          textDirection: TextDirection.ltr,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: _finishOnboarding,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary49,
                              ),
                              child: Text(
                                'skip'.tr(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontFamily:
                                      AppStrings.ibmPlexSansArabicFontFamily,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Hero(
                              tag: 'app-logo',
                              child: Image.asset(
                                ImageAssets.wordmark,
                                width: 94,
                                semanticLabel: 'CPV ARABIA · EBA',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final captionHeight = (c.maxHeight * .21)
                                .clamp(109.0, 148.0)
                                .clamp(0.0, c.maxHeight * .55);
                            final height = c.maxHeight - captionHeight;
                            return VillaStage(
                              controller: cubit.pageController,
                              height: height,
                              child: PageView(
                                controller: cubit.pageController,
                                onPageChanged: cubit.onPageChanged,
                                children: [
                                  for (final caption in const [
                                    OnBoarding1(),
                                    OnBoarding2(),
                                    OnBoarding3(),
                                  ])
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: SizedBox(
                                        height: captionHeight,
                                        width: double.infinity,
                                        child: caption,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        height: 42,
                        child: Center(
                          child: SmoothPageIndicator(
                            controller: cubit.pageController,
                            count: OnboardingCubit.numPages,
                            onDotClicked: go,
                            effect: const ExpandingDotsEffect(
                              activeDotColor: AppColors.secondPrimary,
                              dotColor: Color(0xffa3bdd9),
                              dotHeight: 9,
                              dotWidth: 9,
                              expansionFactor: 3.15,
                              spacing: 10,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
                        child: SizedBox(
                          height: 59,
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () {
                              if (cubit
                                  .pageController
                                  .position
                                  .isScrollingNotifier
                                  .value) {
                                return;
                              }
                              if (state.last) {
                                _finishOnboarding();
                              } else {
                                go(state.page + 1);
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary49,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Align(
                                  alignment: rtl
                                      ? Alignment.centerLeft
                                      : Alignment.centerRight,
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 27,
                                  ),
                                ),
                                AnimatedSwitcher(
                                  duration: Duration(
                                    milliseconds: reduce ? 0 : 180,
                                  ),
                                  child: Text(
                                    (state.last ? 'start_now' : 'next').tr(),
                                    key: ValueKey(state.last),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      fontFamily: AppStrings
                                          .ibmPlexSansArabicFontFamily,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
