import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/features/splash/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (hasCompletedOnboarding, expectedPage) in [
    (false, 'onboarding destination'),
    (true, 'sign-in destination'),
  ]) {
    testWidgets('splash opens only the $expectedPage', (tester) async {
      tester.view.physicalSize = hasCompletedOnboarding
          ? const Size(280, 440)
          : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        'onBoarding': hasCompletedOnboarding,
      });
      final openedRoutes = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: const SplashScreen(),
          routes: {
            Routes.onboardingPageScreenRoute: (_) {
              openedRoutes.add('onboarding destination');
              return const Scaffold(body: Text('onboarding destination'));
            },
            Routes.loginRoute: (_) {
              openedRoutes.add('sign-in destination');
              return const Scaffold(body: Text('sign-in destination'));
            },
          },
        ),
      );

      double? progress() => tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value;

      expect(progress(), 0);
      await tester.pump(const Duration(milliseconds: 2000));
      expect(progress(), allOf(greaterThan(0), lessThan(1)));
      expect(openedRoutes, isEmpty);

      await tester.pump(const Duration(milliseconds: 1200));
      expect(progress(), 1);
      expect(openedRoutes, isEmpty);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(openedRoutes, contains(expectedPage));
      expect(openedRoutes.toSet(), {expectedPage});
      expect(find.text(expectedPage), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });
  }
}
