import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'onboarding_state.dart';

export 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(const OnboardingInitial());

  final pageController = PageController();
  static const numPages = 3;

  void onPageChanged(int page) {
    emit(OnboardingPageChanged(page));
  }

  void goTo(int page, {required bool reduceMotion}) {
    if (!pageController.hasClients) return;
    if (reduceMotion) {
      pageController.jumpToPage(page);
    } else {
      pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 660),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Future<void> close() {
    pageController.dispose();
    return super.close();
  }
}
