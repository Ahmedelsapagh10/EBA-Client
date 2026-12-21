import 'package:flutter/services.dart' show rootBundle, SystemChannels;
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/login/presentation/screens/login_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/config/themes/app_scroll_behavior.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/features/main_screen/widget/add_project_card.dart';
import 'package:eba_client/features/main_screen/widget/inspection_project_card.dart';
import 'package:eba_client/features/main_screen/widget/portfolio_header.dart';
import 'package:eba_client/features/project/presentation/widgets/floor_plan.dart';
import 'package:eba_client/features/project/presentation/widgets/room_scene.dart';
import 'package:eba_client/injector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eba_client/fake/login.dart';
import 'package:eba_client/fake/local_portfolio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  Future<void> open(
    WidgetTester tester,
    String lang, {
    bool signedIn = true,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final portfolio = LocalPortfolio();
    await setupDependencies();
    final login = InternalLogin();
    if (signedIn) {
      final challenge = await login.requestCode(
        InternalLogin.phone.substring(1),
      );
      await login.verifyCode(challenge!, InternalLogin.code);
    }
    registerRepositories(
      login: login,
      projects: portfolio,
      requests: LocalRequests(portfolio, paymentScenario: ''),
    );
    registerCubits();
    // A cached asset future can belong to the previous widget test's clock.
    rootBundle.evict('assets/lang/$lang.json');
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: Locale(lang),
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            scrollBehavior: const AppScrollBehavior(),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: lang == 'ar' ? AppTheme.lightTheme : AppTheme.darkTheme,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            onGenerateInitialRoutes: (_) => [
              AppRoutes.onGenerateRoute(
                RouteSettings(
                  name: signedIn ? Routes.mainRoute : Routes.loginRoute,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  testWidgets(
    'refresh and scrolling keep the portfolio header at the top',
    (t) async {
      await open(t, 'ar');
      final header = find.byType(PortfolioHeader);
      final top = t.getTopLeft(find.byType(CustomScrollView).first).dy;
      expect(t.getTopLeft(header).dy, top);
      final pull = await t.startGesture(t.getCenter(header));
      await pull.moveBy(const Offset(0, 40));
      await pull.moveBy(const Offset(0, 320));
      await t.pump();
      expect(t.getTopLeft(header).dy, top);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      await pull.up();
      await t.pumpAndSettle();
      expect(t.getTopLeft(header).dy, top);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      await t.drag(header, const Offset(0, -200));
      await t.pumpAndSettle();
      expect(t.getTopLeft(header).dy, top);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('home shows the account name and totals without settings', (
    t,
  ) async {
    await open(t, 'ar');
    final name = find.text('عبدالله الحربي');
    final bell = find.byIcon(Icons.notifications_outlined);
    expect(
      t.getCenter(find.text('مرحباً بك 👋')).dy,
      lessThan(t.getCenter(name).dy),
    );
    expect(t.getCenter(bell).dx, lessThan(t.getCenter(name).dx));
    expect(
      t.getCenter(find.byIcon(Icons.logout)).dx,
      lessThan(t.getCenter(bell).dx),
    );
    expect(find.text('EN'), findsNothing);
    expect(find.byIcon(Icons.dark_mode_outlined), findsNothing);
    expect(find.byIcon(Icons.light_mode_outlined), findsNothing);
    expect(find.text('تقارير'), findsOneWidget);
    expect(find.text('ملاحظة'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'النرجس');
    await t.pumpAndSettle();
    expect(find.text('109'), findsOneWidget);
  });

  testWidgets('any numeric login opens the local portfolio and alerts', (
    t,
  ) async {
    await open(t, 'ar', signedIn: false);
    await t.enterText(find.byType(TextField), '٧٧');
    await t.tap(find.text('إرسال رمز التحقق'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    expect(find.textContaining('+966 77'), findsOneWidget);
    await t.enterText(find.byType(EditableText), '٠٠٠٠');
    await t.pumpAndSettle();
    expect(serviceLocator<LoginRepo>().signedIn, isTrue);
    expect(find.text('109'), findsOneWidget);
    expect(find.byType(InspectionProjectCard), findsWidgets);
    await tap(t, find.byIcon(Icons.notifications_outlined));
    expect(find.textContaining('تم اعتماد تقرير التأكيد'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Arabic add card stays above filtered results and opens packages',
    (t) async {
      await open(t, 'ar');
      final card = find.byType(AddProjectCard);
      final plus = find.descendant(
        of: card,
        matching: find.byIcon(Icons.add_rounded),
      );
      final title = find.text('إضافة مشروع جديد');
      expect(find.text('4 مشاريع'), findsOneWidget);
      expect(t.getCenter(plus).dx, greaterThan(t.getCenter(title).dx));
      expect(
        t.getBottomLeft(find.text('مشاريعي المسجلة على رقمك')).dy,
        lessThan(t.getTopLeft(title).dy),
      );
      await t.enterText(find.byType(TextField), 'النرجس');
      await t.pumpAndSettle();
      expect(t.widget<AddProjectCard>(card).projectCount, 1);
      await tap(t, plus);
      expect(find.text('إضافة مشروع جديد'), findsOneWidget);
      expect(find.byType(AddProjectCard), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('cancel and dismiss preserve the account and search', (t) async {
    await open(t, 'ar');
    await t.enterText(find.byType(TextField), 'النرجس');
    await t.pumpAndSettle();
    for (final action in ['cancel', 'outside', 'drag']) {
      await tap(t, find.byIcon(Icons.logout));
      expect(find.text('هل تريد تسجيل الخروج من حسابك؟'), findsOneWidget);
      switch (action) {
        case 'cancel':
          await tap(t, find.text('إلغاء'));
        case 'outside':
          await t.tapAt(const Offset(20, 100));
        case 'drag':
          await t.fling(find.byType(BottomSheet), const Offset(0, 400), 1500);
      }
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(serviceLocator<LoginRepo>().signedIn, isTrue);
      expect(find.text('النرجس'), findsOneWidget);
    }
  });

  testWidgets(
    'Android root back confirms app exit separately from logout',
    (t) async {
      await open(t, 'ar');
      var exits = 0;
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('الخروج من التطبيق'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(exits, 0);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.text('خروج'));
      expect(exits, 1);
      expect(serviceLocator<LoginRepo>().signedIn, isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'logout clears the session and protected routes return to login',
    (t) async {
      await open(t, 'en');
      await tap(t, find.byIcon(Icons.logout));
      expect(serviceLocator<LoginRepo>().signedIn, isTrue);
      await tap(t, find.widgetWithText(ElevatedButton, 'Sign out'));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(serviceLocator<LoginRepo>().signedIn, isFalse);
      Navigator.of(
        t.element(find.byType(LoginScreen)),
      ).pushNamed(Routes.mainRoute);
      await t.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(InspectionProjectCard), findsNothing);
    },
  );
  testWidgets(
    'selection is scoped to the project and quick preview is preserved',
    (t) async {
      await open(t, 'ar');
      await tap(t, find.byTooltip('ملخص المشروع').first);
      await tap(t, find.text('عرض المشروع'));
      await tap(t, find.byIcon(Icons.fact_check_outlined).last);
      await tap(t, find.byType(Checkbox).first);
      expect(find.text('تم تحديد 38'), findsOneWidget);
      await tap(t, find.byType(BackButton));
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, 500));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'النرجس');
      await t.pumpAndSettle();
      await tap(t, find.byType(InspectionProjectCard).first);
      await tap(t, find.byIcon(Icons.fact_check_outlined).last);
      expect(find.text('تقرير مفصّل'), findsNothing);
      expect(find.textContaining('52/52'), findsOneWidget);
    },
  );
  testWidgets(
    'Arabic project to finding, tour, plan, selected report and matrix',
    (t) async {
      await open(t, 'ar');
      expect(find.text('109'), findsOneWidget);
      await tap(t, find.byType(InspectionProjectCard).first);
      await tap(t, find.byIcon(Icons.fact_check_outlined).last);
      await tap(t, find.text('قائمة'));
      await t.enterText(find.byType(TextField), 'N-020');
      await t.pumpAndSettle();
      await tap(t, find.text('N-020').last);
      await tap(t, find.text('إضافة للتقرير'));
      await tap(t, find.text('عرض في الجولة'));
      final panorama = find.byType(RoomScene).first;
      expect(t.widget<RoomScene>(panorama).focus!.code, 'N-020');
      await t.drag(panorama, const Offset(-180, 0));
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.expand_more).first);
      expect(find.text('اختر الغرفة'), findsOneWidget);
      expect(find.byType(FloorPlan), findsWidgets);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.map_outlined).last);
      expect(t.widget<FloorPlan>(find.byType(FloorPlan)).focus!.code, 'N-020');
      await tap(t, find.byTooltip('تكبير'));
      await tap(t, find.text('تقرير مفصّل'));
      expect(find.text('معاينة التقرير'), findsOneWidget);
      expect(find.byType(FloorPlan), findsOneWidget);
      await tap(t, find.byType(BackButton));
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.fact_check_outlined).last);
      await tap(t, find.text('مصفوفة'));
      expect(find.byType(DataTable), findsOneWidget);
      final table = t.widget<DataTable>(find.byType(DataTable));
      table.rows.first.cells.firstWhere((cell) => cell.onTap != null).onTap!();
      await t.pumpAndSettle();
      expect(find.byType(InputChip), findsNWidgets(4));
      await tap(t, find.byTooltip('تصفية الملاحظات'));
      await tap(t, find.text('مسح الكل').last);
      await tap(t, find.text('عرض 38 ملاحظة'));
      expect(find.byType(InputChip), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'English dark checkout through SADAD receipt to requested project',
    (t) async {
      await open(t, 'en');
      expect(
        t.getCenter(find.byIcon(Icons.add_rounded)).dx,
        lessThan(t.getCenter(find.text('New inspection request')).dx),
      );
      await tap(t, find.text('New inspection request'));
      await tap(t, find.text('Basic'));
      await tap(t, find.text('Continue'));
      Future<void> enter(String key, String value) async {
        final field = find.byKey(ValueKey(key)).last;
        await t.ensureVisible(field);
        await t.enterText(field, value);
        await t.pumpAndSettle();
      }

      await enter('email', 'client@example.org');
      await tap(t, find.byKey(const ValueKey('city')));
      await tap(t, find.text('الرياض').last);
      await tap(t, find.text('400 m² or less'));
      await tap(t, find.byKey(const ValueKey('purpose')));
      await tap(t, find.text('Buying a property').last);
      await enter('floors', '٢');
      await tap(t, find.text('Continue'));
      await tap(t, find.text('SADAD'));
      await enter('national_id', '1234567890');
      await tap(t, find.text('Generate SADAD number'));
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(find.text('SADAD number issued'), findsOneWidget);
      await tap(t, find.text('View project'));
      expect(find.textContaining('P-1108'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
