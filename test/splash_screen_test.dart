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

      await tester.pump(const Duration(milliseconds: 3400));
      await tester.pumpAndSettle();

      expect(openedRoutes, contains(expectedPage));
      expect(openedRoutes.toSet(), {expectedPage});
      expect(find.text(expectedPage), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });
  }
}
