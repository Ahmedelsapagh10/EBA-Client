import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/core/widgets/request_content_state.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:flutter/services.dart' show rootBundle, SystemChannels;
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/login/presentation/screens/login_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/config/themes/app_scroll_behavior.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/features/inspection_request/presentation/widgets/request_footer.dart';
import 'package:eba_client/features/main_screen/widget/add_project_card.dart';
import 'package:eba_client/features/main_screen/widget/inspection_project_card.dart';
import 'package:eba_client/features/main_screen/widget/portfolio_header.dart';
import 'package:eba_client/features/project/presentation/widgets/floor_plan.dart';
import 'package:eba_client/features/project/presentation/widgets/project_app_bar.dart';
import 'package:eba_client/features/project/presentation/widgets/project_overview.dart';
import 'package:eba_client/features/project/presentation/widgets/project_stages.dart';
import 'package:eba_client/features/project/presentation/widgets/room_scene.dart';
import 'package:eba_client/injector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/local_notifications.dart';
import 'support/login.dart';
import 'support/local_portfolio.dart';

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
    LocalPortfolio? projects,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final portfolio = projects ?? LocalPortfolio();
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
      notifications: LocalNotifications(),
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

  testWidgets('portfolio retries a failed and then empty response', (t) async {
    final projects = _RecoveringPortfolio();
    await open(t, 'ar', projects: projects);
    final state = find.byType(RequestContentState);
    final retry = find.descendant(
      of: state,
      matching: find.bySubtype<FilledButton>(),
    );

    expect(t.widget<RequestContentState>(state).isEmpty, isFalse);
    await tap(t, retry);
    expect(t.widget<RequestContentState>(state).isEmpty, isTrue);
    await tap(t, retry);
    expect(state, findsNothing);
    expect(find.byType(InspectionProjectCard), findsWidgets);
    expect(projects.calls, 3);
  });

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
      final refreshShimmer = find.byKey(
        const ValueKey('portfolio-refresh-shimmer'),
      );
      expect(refreshShimmer, findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      await pull.up();
      await t.pumpAndSettle();
      expect(t.getTopLeft(header).dy, top);
      expect(refreshShimmer, findsNothing);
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

  testWidgets('Arabic package selection updates services and the fixed total', (
    t,
  ) async {
    await open(t, 'ar');
    await tap(t, find.byType(AddProjectCard));
    final next = find.text('التالي');
    final previous = find.text('السابق');
    final button = find.ancestor(of: next, matching: find.byType(FilledButton));
    final footer = find.byType(RequestFooter);
    Finder footerAmount(String amount) =>
        find.descendant(of: footer, matching: find.text(amount));
    final firstButtonBounds = t.getRect(button);
    expect(find.text('طلب فحص عقار'), findsOneWidget);
    expect(find.text('اختر باقة لعرض الإجمالي'), findsOneWidget);
    expect(previous, findsNothing);
    expect(firstButtonBounds.width, t.getSize(footer).width - 28);
    expect(
      t.getTopLeft(find.text('3,000')).dy,
      greaterThan(t.getBottomLeft(find.text('الشاملة')).dy),
    );
    expect(find.text('تقييم جودة الخرسانة'), findsNothing);

    await tap(t, next);
    expect(find.text('اختر باقة أو خدمة واحدة على الأقل'), findsOneWidget);
    await tap(t, find.text('1,462'));
    expect(find.text('تقييم جودة الخرسانة'), findsOneWidget);
    expect(footerAmount('1,462 ريال'), findsOneWidget);
    expect(find.text('قبل الضريبة'), findsOneWidget);
    await tap(t, find.text('صمّم باقتك الخاصة'));
    await tap(t, find.text('تقييم جودة الخرسانة'));
    expect(footerAmount('360 ريال'), findsOneWidget);
    expect(t.getRect(button), firstButtonBounds);

    await t.tap(next);
    await t.pump();
    final detailsTitle = find.text('أكمل معلوماتك');
    final enteringTitleY = t.getTopLeft(detailsTitle).dy;
    await t.pumpAndSettle();
    expect(enteringTitleY, greaterThan(t.getTopLeft(detailsTitle).dy));
    expect(t.getRect(button).width, firstButtonBounds.width);
    expect(t.getRect(button).bottom, lessThan(firstButtonBounds.bottom));
    expect(t.getTopLeft(previous).dy, greaterThan(t.getRect(button).bottom));
    await tap(t, previous);
    expect(footerAmount('360 ريال'), findsOneWidget);
    expect(previous, findsNothing);
    expect(t.getRect(button), firstButtonBounds);

    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pump();
    await t.tap(next);
    await t.pump();
    final reducedMotionTitleY = t.getTopLeft(detailsTitle).dy;
    await t.pumpAndSettle();
    expect(t.getTopLeft(detailsTitle).dy, reducedMotionTitleY);

    t.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    expect(footerAmount('360 ريال'), findsNothing);
    expect(next.hitTestable(), findsOneWidget);
    expect(previous.hitTestable(), findsOneWidget);
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    await tap(t, previous);

    await tap(t, find.byIcon(Icons.close));
    expect(find.byType(AddProjectCard), findsOneWidget);
    expect(t.takeException(), isNull);
  });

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
    'selection is scoped to the project and project card matches HTML without info button',
    (t) async {
      await open(t, 'ar');
      expect(find.byIcon(Icons.info_outline), findsNothing);
      await tap(t, find.byType(InspectionProjectCard).first);
      await tap(t, find.byIcon(Icons.format_list_bulleted).last);
      await tap(t, find.text('تحديد الكل'));
      expect(find.text('تم تحديد 38'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ProjectOverview), findsOneWidget);
      await tap(
        t,
        find.descendant(
          of: find.byType(ProjectAppBar),
          matching: find.byIcon(Icons.chevron_left),
        ),
      );
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, 500));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'النرجس');
      await t.pumpAndSettle();
      await tap(t, find.byType(InspectionProjectCard).first);
      await tap(t, find.byIcon(Icons.format_list_bulleted).last);
      expect(find.text('تقرير مفصّل'), findsNothing);
      expect(find.text('52 من 52'), findsOneWidget);
    },
  );

  testWidgets(
    'existing project statuses share one overview and report layout',
    (t) async {
      await open(t, 'ar');
      for (final (name, reports, progress) in [
        ('الياسمين', 2, 6),
        ('النرجس', 1, 4),
        ('الملقا', 1, 3),
        ('حطين', 0, 1),
      ]) {
        await t.enterText(find.byType(TextField), name);
        await t.pumpAndSettle();
        await tap(t, find.byType(InspectionProjectCard));
        expect(find.byType(ProjectOverview), findsOneWidget);
        final stages = t.widget<ProjectStages>(find.byType(ProjectStages));
        expect(stages.project.status.progress, progress);
        final overview = find.byKey(const PageStorageKey('overview'));
        await t.scrollUntilVisible(
          find.text('بيانات المشروع'),
          130,
          scrollable: find
              .descendant(of: overview, matching: find.byType(Scrollable))
              .first,
        );
        expect(find.byTooltip('معاينة التقرير'), findsNWidgets(reports));
        if (reports == 0) {
          expect(find.text('يصدر بعد اعتماد زيارة الفحص'), findsOneWidget);
        }
        if (reports < 2) {
          expect(find.text('لم تتم الزيارة التأكيدية بعد'), findsOneWidget);
        }
        await tap(
          t,
          find.descendant(
            of: find.byType(ProjectAppBar),
            matching: find.byIcon(Icons.chevron_left),
          ),
        );
      }
    },
  );

  testWidgets(
    'project stages and selectable details survive scrolling and tab changes',
    (t) async {
      await open(t, 'ar');
      await tap(t, find.byType(InspectionProjectCard).first);
      expect(find.byType(ProjectStages), findsOneWidget);
      final overview = find.byKey(const PageStorageKey('overview'));
      final area = find.widgetWithText(SelectableText, '420 م²');
      await t.scrollUntilVisible(
        area,
        200,
        scrollable: find
            .descendant(of: overview, matching: find.byType(Scrollable))
            .first,
      );
      await t.pumpAndSettle();
      expect(area.hitTestable(), findsOneWidget);
      final areaPosition = t.getTopLeft(area);
      await tap(t, find.byIcon(Icons.format_list_bulleted).last);
      await tap(t, find.byIcon(Icons.home_outlined).last);
      expect(t.getTopLeft(area), areaPosition);
      await t.scrollUntilVisible(
        find.text('طلب الفحص'),
        -200,
        scrollable: find
            .descendant(of: overview, matching: find.byType(Scrollable))
            .first,
      );
      await t.pumpAndSettle();
      expect(find.text('طلب الفحص').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Arabic project to finding, tour, plan, selected report and matrix',
    (t) async {
      final projects = _PendingReportPortfolio();
      await open(t, 'ar', projects: projects);
      expect(find.text('109'), findsOneWidget);
      await tap(t, find.byType(InspectionProjectCard).first);
      await tap(t, find.byIcon(Icons.format_list_bulleted).last);
      await tap(t, find.text('قائمة'));
      await t.enterText(find.byType(TextField), 'N-020');
      await t.pumpAndSettle();
      await tap(t, find.text('N-020').last);
      await tap(t, find.text('إضافة للتقرير'));
      await tap(t, find.text('عرض في الجولة'));
      await tap(t, find.text('تقرير مفصّل'));
      expect(projects.submissions, hasLength(1));
      expect(projects.submissions.single, hasLength(1));
      expect(projects.detailChecks, 1);
      final panorama = find.byType(RoomScene).first;
      expect(t.widget<RoomScene>(panorama).focus!.code, 'N-020');
      await t.drag(panorama, const Offset(-180, 0));
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.expand_more).first);
      expect(find.text('اختر الغرفة'), findsOneWidget);
      expect(find.byType(FloorPlan), findsWidgets);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, find.byIcon(Icons.dashboard_outlined).last);
      expect(t.widget<FloorPlan>(find.byType(FloorPlan)).focus!.code, 'N-020');
      await tap(t, find.byTooltip('تكبير'));
      await tap(t, find.byIcon(Icons.format_list_bulleted).last);
      await tap(t, find.text('تقرير مفصّل'));
      expect(projects.submissions, hasLength(1));
      expect(projects.detailChecks, 2);
      await tap(t, find.text('مصفوفة'));
      expect(find.byType(DataTable), findsOneWidget);
      final table = t.widget<DataTable>(find.byType(DataTable));
      table.rows
          .expand((row) => row.cells)
          .firstWhere((cell) => cell.onTap != null)
          .onTap!();
      await t.pumpAndSettle();
      expect(find.byType(InputChip), findsNWidgets(4));
      await tap(t, find.byTooltip('تصفية الملاحظات'));
      await tap(t, find.text('مسح الكل').last);
      await tap(t, find.text('عرض 1 ملاحظة'));
      expect(find.byType(InputChip), findsNothing);
      expect(find.text('1 من 38'), findsOneWidget);
      await tap(t, find.byTooltip('مسح البحث'));
      expect(find.text('38 من 38'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('Arabic checkout shows conditional fields and the paid receipt', (
    t,
  ) async {
    await open(t, 'ar');
    await tap(t, find.byType(AddProjectCard));
    await tap(t, find.text('الشاملة'));
    await tap(t, find.text('التالي'));
    expect(find.text('أكمل معلوماتك'), findsOneWidget);
    Future<void> enter(String key, String value) async {
      final field = find.byKey(ValueKey(key)).last;
      await t.ensureVisible(field);
      await t.enterText(field, value);
      await t.pumpAndSettle();
    }

    await enter('email', 'client@example.org');
    await tap(t, find.byKey(const ValueKey('city')));
    await tap(t, find.text('الرياض').last);
    await tap(t, find.text('أكثر من ٤٠٠ م²'));
    await enter('size', '٤٥٠');
    await tap(t, find.byType(CheckboxListTile));
    await tap(t, find.byKey(const ValueKey('purpose')));
    await tap(t, find.text('استلام عقار').last);
    await enter('floors', '٥');
    await tap(t, find.text('التالي'));

    await tap(t, find.text('فاتورة ضريبية'));
    for (final field in [
      'business',
      'vat',
      'short_address',
      'building_number',
      'street',
      'district',
      'postal',
    ]) {
      expect(find.byKey(ValueKey(field)), findsWidgets);
    }
    await tap(t, find.text('فاتورة ضريبية مبسطة'));
    expect(find.byKey(const ValueKey('vat')), findsNothing);
    await tap(t, find.text('سداد'));
    expect(find.byKey(const ValueKey('national_id')), findsWidgets);
    await tap(t, find.text('STC Bank'));
    expect(find.byKey(const ValueKey('national_id')), findsNothing);
    expect(
      find.text('لا يُطلب إدخال بيانات بطاقتك في هذه الشاشة'),
      findsOneWidget,
    );
    await tap(t, find.text('مدى / البطاقة الائتمانية / Apple Pay'));
    final pay = find.text('ادفع الآن');
    final footer = find.byType(RequestFooter);
    expect(
      find.descendant(of: footer, matching: find.text('3,881.25 ريال')),
      findsOneWidget,
    );
    expect(find.text('المبلغ المستحق'), findsOneWidget);
    expect(pay.hitTestable(), findsOneWidget);
    await tap(t, pay);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('تم استلام طلبك بنجاح'), findsOneWidget);
    expect(find.text('المبلغ المدفوع'), findsOneWidget);
    expect(find.text('عرض المشروع').hitTestable(), findsOneWidget);
    await tap(t, find.text('عرض المشروع'));
    expect(find.byType(ProjectOverview), findsOneWidget);
    expect(find.text('طلب فحص — الرياض').hitTestable(), findsWidgets);
    expect(find.text('مراحل المشروع').hitTestable(), findsOneWidget);
    expect(find.text('تم استلام طلبك').hitTestable(), findsOneWidget);
    final overview = find.byKey(const PageStorageKey('overview'));
    await t.scrollUntilVisible(
      find.text('لم تتم الزيارة التأكيدية بعد'),
      120,
      scrollable: find
          .descendant(of: overview, matching: find.byType(Scrollable))
          .first,
    );
    expect(find.text('يصدر بعد اعتماد زيارة الفحص'), findsOneWidget);
    final location = find.text('الموقع');
    await t.scrollUntilVisible(
      location,
      200,
      scrollable: find
          .descendant(of: overview, matching: find.byType(Scrollable))
          .first,
    );
    expect(find.widgetWithText(SelectableText, '450 m²'), findsOneWidget);
    expect(location.hitTestable(), findsOneWidget);
    expect(find.text('نظرة عامة').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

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

class _RecoveringPortfolio extends LocalPortfolio {
  int calls = 0;

  @override
  Future<Portfolio> getProjects(String language, {String? search}) async {
    calls++;
    if (calls == 1) throw const ServerException();
    if (calls == 2) {
      return const Portfolio(name: 'Client', phone: '', projects: []);
    }
    return super.getProjects(language, search: search);
  }
}

class _PendingReportPortfolio extends LocalPortfolio {
  final submissions = <Set<int>>[];
  int detailChecks = 0;

  @override
  Future<PartialReportResponse> createPartialInspectionReport(
    String projectUuid,
    Set<int> ticketIds, {
    String language = 'ar',
  }) async {
    submissions.add(ticketIds);
    return const PartialReportResponse();
  }

  @override
  Future<List<Uri>> getPartialInspectionReportUrls(
    String projectUuid,
    String language,
  ) async {
    detailChecks++;
    return const [];
  }
}
