import 'package:flutter/foundation.dart';

@immutable
abstract class OnboardingState {
  const OnboardingState(this.page);

  final int page;

  bool get last => page == 2;
}

class OnboardingInitial extends OnboardingState {
  const OnboardingInitial() : super(0);
}

class OnboardingPageChanged extends OnboardingState {
  const OnboardingPageChanged(super.page);
}
