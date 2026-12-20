part of 'onboarding_cubit.dart';

@immutable
class OnboardingState {
  const OnboardingState(this.page);
  final int page;
  bool get last => page == OnboardingCubit.numPages - 1;
}
