import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/features/on_boarding/screen/onboarding_screen.dart';
import 'package:eba_client/features/on_boarding/widgets/scene_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> open(
    WidgetTester t, {
    String lang = 'ar',
    bool reduce = false,
    Size size = const Size(390, 844),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    rootBundle.evict('assets/lang/$lang.json');
    await t.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: Locale(lang),
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            routes: {
              Routes.loginRoute: (_) => const Scaffold(body: Text('Sign in')),
            },
            home: MediaQuery(
              data: MediaQueryData(size: size, disableAnimations: reduce),
              child: const OnBoardingScreen(),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  ScenePainter scene(WidgetTester t) => t
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<ScenePainter>()
      .single;

  testWidgets(
    'rotation, reversible Arabic swipe, draggable lens, report and sign-in',
    (t) async {
      await open(t);
      expect(t.getCenter(find.byType(Image)).dx, greaterThan(195));
      await t.drag(
        find.byKey(const ValueKey('rotate-villa')),
        const Offset(-100, 0),
      );
      await t.pumpAndSettle();
      expect(scene(t).rotation, isNot(0));
      expect(scene(t).page, 0);
      final swipe = await t.startGesture(const Offset(65, 285));
      await swipe.moveBy(const Offset(40, 0));
      await swipe.moveBy(const Offset(123, 0));
      await t.pump();
      expect(scene(t).page, inExclusiveRange(0, 1));
      await swipe.moveBy(const Offset(-133, 0));
      await swipe.up();
      await t.pumpAndSettle();
      expect(scene(t).page, 0);
      await t.dragFrom(const Offset(40, 290), const Offset(310, 0));
      await t.pumpAndSettle();
      expect(scene(t).page, 1);
      await t.drag(
        find.byKey(const ValueKey('move-lens')),
        const Offset(-58, -60),
      );
      await t.pumpAndSettle();
      expect(scene(t).lens, isNot(initialLens));
      await t.tap(find.byKey(const ValueKey('finding-1')));
      await t.pumpAndSettle();
      expect(scene(t).finding, 1);
      expect(find.text('التوصيلات الكهربائية'), findsOneWidget);
      await t.tap(find.byType(FilledButton));
      await t.pumpAndSettle();
      expect(scene(t).page, 2);
      await t.tap(find.byKey(const ValueKey('review-report')));
      await t.pumpAndSettle();
      expect(scene(t).review, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onBoarding'), isNull);
      await t.tap(find.text('ابدأ الآن'));
      await t.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget);
      expect(prefs.getBool('onBoarding'), isTrue);
    },
  );
  testWidgets('English, small screens, reduced motion and skip', (t) async {
    await open(t, lang: 'en', size: const Size(280, 440), reduce: true);
    expect(t.getCenter(find.byType(Image)).dx, greaterThan(140));
    await t.tap(find.text('Continue'));
    await t.pump();
    expect(scene(t).page, 1);
    await t.dragFrom(const Offset(244, 102), const Offset(-230, 0));
    await t.pumpAndSettle();
    expect(scene(t).page, 2);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool('onBoarding'),
      isTrue,
    );
  });
}
