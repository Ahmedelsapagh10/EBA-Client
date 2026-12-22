import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/utils/app_fonts.dart';
import 'package:eba_client/core/widgets/custom_button.dart';
import 'package:eba_client/core/widgets/loading_shimmer.dart';

void main() {
  test('light and dark themes and shared styles use IBM Plex Sans Arabic', () {
    const family = 'IBM Plex Sans Arabic';
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      for (final text in [theme.textTheme, theme.primaryTextTheme]) {
        expect(text.headlineLarge?.fontFamily, family);
        expect(text.titleMedium?.fontFamily, family);
        expect(text.bodyLarge?.fontFamily, family);
        expect(text.labelLarge?.fontFamily, family);
      }
    }
    expect(getRegularStyle(fontSize: 16).fontFamily, family);
    expect(getBoldStyle(fontSize: 16).fontFamily, family);
  });

  testWidgets('custom button keeps long Arabic text visible', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(280, 180);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: CustomButton(
              title:
                  '\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644 \u0625\u0644\u0649 \u0627\u0644\u062d\u0633\u0627\u0628',
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(CustomButton)).height,
      greaterThanOrEqualTo(52),
    );
    expect(
      find.text(
        '\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644 \u0625\u0644\u0649 \u0627\u0644\u062d\u0633\u0627\u0628',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shimmer keeps its placeholder when motion is reduced', (
    tester,
  ) async {
    Widget preview({required bool reducedMotion}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: const Scaffold(
          body: LoadingShimmerBlock(width: 120, height: 20),
        ),
      ),
    );

    await tester.pumpWidget(preview(reducedMotion: false));
    expect(find.byType(ShaderMask), findsOneWidget);

    await tester.pumpWidget(preview(reducedMotion: true));
    await tester.pumpAndSettle();
    expect(find.byType(ShaderMask), findsNothing);
    expect(tester.getSize(find.byType(ShimmerBlock)), const Size(120, 20));
  });
}
