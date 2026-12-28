import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/config/themes/app_scroll_behavior.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'support/local_notifications.dart';
import 'support/local_portfolio.dart';
import 'support/login.dart';
import 'package:eba_client/features/login/presentation/screens/login_screen.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/notifications/cubit/notifications_cubit.dart';
import 'package:eba_client/features/notifications/cubit/notifications_state.dart';
import 'package:eba_client/features/notifications/data/model/client_notification.dart';
import 'package:eba_client/features/notifications/data/notifications_repo.dart';
import 'package:eba_client/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/presentation/screens/project_screen.dart';
import 'package:eba_client/features/project/presentation/widgets/notes_view.dart';
import 'package:eba_client/features/project/presentation/widgets/project_app_bar.dart';
import 'package:eba_client/features/project/presentation/widgets/room_scene.dart';
import 'package:eba_client/injector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingNotificationsRepo extends NotificationsRepo {
  _FailingNotificationsRepo(this._initial, {this.failMutations = false});

  final List<ClientNotification> _initial;
  final bool failMutations;

  @override
  Future<List<ClientNotification>> getNotifications(String language) async {
    if (!failMutations) throw const ServerException();
    return _initial;
  }

  @override
  Future<void> setReadStatus(
    String notificationId, {
    required bool isRead,
  }) async {
    throw const ServerException();
  }

  @override
  Future<void> markAllAsRead() async {
    throw const ServerException();
  }
}

class _CountingNotificationsRepo extends NotificationsRepo {
  int unreadCalls = 0;
  int listCalls = 0;

  @override
  Future<int> getUnreadCount(String language) async {
    unreadCalls++;
    return 5;
  }

  @override
  Future<List<ClientNotification>> getNotifications(String language) async {
    listCalls++;
    return const [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('NotificationsCubit', () {
    test('emits explicit Initial, Loading, Loaded and Error states', () async {
      final cubit = NotificationsCubit(LocalNotifications());
      expect(cubit.state, isA<NotificationsInitial>());
      final states = <NotificationsState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load('ar');
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [
        NotificationsLoading,
        NotificationsLoaded,
      ]);
      expect(cubit.state.items, hasLength(6));
      expect(cubit.state.unreadCount, 4);
      await sub.cancel();
      await cubit.close();

      final failing = NotificationsCubit(_FailingNotificationsRepo(const []));
      final failStates = <NotificationsState>[];
      final failSub = failing.stream.listen(failStates.add);
      await failing.load('ar');
      await Future<void>.delayed(Duration.zero);
      expect(failStates.map((s) => s.runtimeType), [
        NotificationsLoading,
        NotificationsError,
      ]);
      await failSub.cancel();
      await failing.close();
    });

    test(
      'toggles read/unread, filters unread, marks all read, and navigates',
      () async {
        final cubit = NotificationsCubit(LocalNotifications());
        await cubit.load('ar');
        final first = cubit.state.items.first;
        expect(first.isRead, isFalse);

        await cubit.toggleRead(first);
        expect(cubit.state.items.first.isRead, isTrue);
        expect(cubit.state.unreadCount, 3);

        await cubit.toggleRead(cubit.state.items.first);
        expect(cubit.state.items.first.isRead, isFalse);
        expect(cubit.state.unreadCount, 4);

        cubit.setFilter(NotificationFilter.unread);
        expect(cubit.state.visible, hasLength(4));
        expect(cubit.state.visible.every((n) => !n.isRead), isTrue);

        final states = <NotificationsState>[];
        final sub = cubit.stream.listen(states.add);
        await cubit.openNotification(cubit.state.items.first);
        await Future<void>.delayed(Duration.zero);
        expect(states.last, isA<NotificationNavigate>());
        expect(
          (states.last as NotificationNavigate).notification.isRead,
          isTrue,
        );
        expect(cubit.state.unreadCount, 3);
        await sub.cancel();

        await cubit.markAllAsRead();
        expect(cubit.state.unreadCount, 0);
        expect(cubit.state.visible, isEmpty);
        await cubit.close();
      },
    );

    test(
      'rolls back read status and markAllAsRead on ServerException',
      () async {
        final initial = await LocalNotifications().getNotifications('en');
        final repo = _FailingNotificationsRepo(initial, failMutations: true);
        final cubit = NotificationsCubit(repo);
        await cubit.load('en');
        final unreadBefore = cubit.state.unreadCount;

        await cubit.toggleRead(cubit.state.items.first);
        expect(cubit.state, isA<NotificationsError>());
        expect(cubit.state.items.first.isRead, isFalse);
        expect(cubit.state.unreadCount, unreadBefore);

        await cubit.markAllAsRead();
        expect(cubit.state, isA<NotificationsError>());
        expect(cubit.state.unreadCount, unreadBefore);
        await cubit.close();
      },
    );
  });

  group('NotificationsScreen and routing', () {
    Future<void> openApp(
      WidgetTester tester, {
      String lang = 'ar',
      bool signedIn = true,
      String initialRoute = Routes.mainRoute,
    }) async {
      tester.view.physicalSize = const Size(390, 844);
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
        notifications: LocalNotifications(),
      );
      registerCubits();
      rootBundle.evict('assets/lang/$lang.json');
      final account = await portfolio.getProjects(lang);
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
              theme: AppTheme.lightTheme,
              onGenerateRoute: AppRoutes.onGenerateRoute,
              onGenerateInitialRoutes: (_) => [
                AppRoutes.onGenerateRoute(
                  RouteSettings(
                    name: initialRoute,
                    arguments: initialRoute == Routes.notifications
                        ? account
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test(
      'MainCubit.load does not fetch unread count or notifications',
      () async {
        final countingRepo = _CountingNotificationsRepo();
        final cubit = MainCubit(
          LocalPortfolio(),
          InternalLogin(),
          countingRepo,
        );
        addTearDown(cubit.close);

        await cubit.load('ar');
        expect(cubit.state, isA<MainLoaded>());
        expect(cubit.state.unreadCount, 0);
        expect(countingRepo.unreadCalls, 0);
        expect(countingRepo.listCalls, 0);
      },
    );

    testWidgets(
      'bell opens NotificationsScreen, toggles read/unread, and updates badge',
      (t) async {
        await openApp(t, lang: 'ar');
        expect(
          find.descendant(of: find.byType(Badge), matching: find.text('4')),
          findsNothing,
        );

        await t.tap(find.byTooltip('الإشعارات'));
        await t.pumpAndSettle();
        expect(find.byType(NotificationsScreen), findsOneWidget);
        expect(find.text('الإشعارات (4)'), findsOneWidget);

        await t.tap(find.byTooltip('تحديد كمقروء').first);
        await t.pumpAndSettle();
        expect(find.text('الإشعارات (3)'), findsOneWidget);

        await t.tap(find.text('قراءة الكل'));
        await t.pumpAndSettle();
        expect(find.text('الإشعارات'), findsOneWidget);

        await t.tap(find.text('غير مقروءة'));
        await t.pumpAndSettle();
        expect(find.text('لا توجد إشعارات غير مقروءة'), findsOneWidget);

        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
        expect(
          find.descendant(of: find.byType(Badge), matching: find.text('0')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'tapping report notification opens ProjectScreen on notes tab and marks read',
      (t) async {
        await openApp(t, lang: 'ar');
        await t.tap(find.byTooltip('الإشعارات'));
        await t.pumpAndSettle();

        await t.tap(find.text('تقرير الفحص متاح الآن'));
        await t.pumpAndSettle();
        expect(find.byType(ProjectScreen), findsOneWidget);
        expect(find.byType(NotesViewPanel), findsOneWidget);

        await t.tap(
          find.descendant(
            of: find.byType(ProjectAppBar),
            matching: find.byIcon(Icons.chevron_left),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('الإشعارات (3)'), findsOneWidget);
      },
    );

    testWidgets('tapping tour notification opens ProjectScreen on tour tab', (
      t,
    ) async {
      await openApp(t, lang: 'ar');
      await t.tap(find.byTooltip('الإشعارات'));
      await t.pumpAndSettle();

      await t.scrollUntilVisible(
        find.text('الجولة الافتراضية 360° جاهزة'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('الجولة الافتراضية 360° جاهزة'));
      await t.pumpAndSettle();
      expect(find.byType(ProjectScreen), findsOneWidget);
      expect(find.byType(RoomScene), findsWidgets);
    });

    testWidgets('tapping new request notification opens RequestScreen', (
      t,
    ) async {
      await openApp(t, lang: 'ar');
      await t.tap(find.byTooltip('الإشعارات'));
      await t.pumpAndSettle();

      await t.scrollUntilVisible(
        find.text('اطلب فحص عقار جديد'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('اطلب فحص عقار جديد'));
      await t.pumpAndSettle();
      expect(find.text('طلب فحص عقار'), findsOneWidget);
    });

    testWidgets('unauthenticated notifications route redirects to login', (
      t,
    ) async {
      await openApp(
        t,
        lang: 'en',
        signedIn: false,
        initialRoute: Routes.notifications,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(NotificationsScreen), findsNothing);
    });

    test('ProjectCubit.load respects initialTab when notes exist', () async {
      final repo = LocalPortfolio();
      final project = (await repo.getProjects('ar')).projects.first;
      final cubit = ProjectCubit(repo, project);
      addTearDown(cubit.close);

      await cubit.load('ar', initialTab: ProjectTab.tour);
      expect(cubit.state.tab, ProjectTab.tour);
      expect(cubit.state.room, isNotNull);

      final scheduled = (await repo.getProjects('ar')).projects.last;
      final scheduledCubit = ProjectCubit(repo, scheduled);
      addTearDown(scheduledCubit.close);
      await scheduledCubit.load('ar', initialTab: ProjectTab.notes);
      expect(scheduledCubit.state.tab, ProjectTab.overview);
    });
  });
}
