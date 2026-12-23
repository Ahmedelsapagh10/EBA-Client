import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/widgets/custom_button.dart';
import 'package:eba_client/core/widgets/custom_text_field.dart';
import 'package:eba_client/features/login/cubit/login_cubit.dart';
import 'support/login.dart';
import 'package:eba_client/features/login/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> openLogin(
    WidgetTester tester,
    Locale locale, {
    bool acceptAny = true,
  }) async {
    rootBundle.evict('assets/lang/${locale.languageCode}.json');
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: locale,
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            theme: AppTheme.lightTheme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            routes: {
              Routes.mainRoute: (_) =>
                  const Scaffold(body: Text('Projects destination')),
            },
            home: BlocProvider(
              create: (_) => LoginCubit(InternalLogin(acceptAny: acceptAny)),
              child: const LoginScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpCodeFrame(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Arabic forms align and preserve input when the keyboard opens', (
    tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(390, 844);
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);
    addTearDown(view.resetViewInsets);
    await openLogin(tester, const Locale('ar'));
    final field = find.byType(CustomTextField);
    final button = find.byType(CustomButton);
    final house = find.image(
      const AssetImage('assets/images/login_building.jpg'),
    );
    expect(house, findsOneWidget);
    expect(tester.getSize(house).aspectRatio, closeTo(713 / 406, .01));
    final phoneButton = tester.getRect(button);
    expect(tester.getSize(field).width, phoneButton.width);
    await tester.enterText(find.byType(TextField), InternalLogin.phone);
    view.viewInsets = const FakeViewPadding(bottom: 340);
    await tester.pumpAndSettle();
    expect(house, findsNothing);
    expect(tester.getBottomLeft(button).dy, lessThan(504));
    await tester.tap(button);
    await pumpCodeFrame(tester);
    expect(find.byType(Pinput), findsOneWidget);
    expect(find.text('تأكيد الدخول'), findsOneWidget);
    expect(tester.getBottomLeft(button).dy, lessThan(504));
    view.resetViewInsets();
    await pumpCodeFrame(tester);
    expect(house, findsOneWidget);
    expect(tester.getRect(button).left, phoneButton.left);
    expect(tester.getRect(button).width, phoneButton.width);
    await tester.tap(find.byKey(const Key('login_edit_phone')));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNothing);
    expect(
      tester.widget<CustomTextField>(field).controller.text,
      InternalLogin.phone.substring(1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates the mobile number and verifies the internal code', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openLogin(tester, const Locale('en'), acceptAny: false);

    final phone = find.byType(TextField);
    final send = find.text('Send Verification Code');
    expect(phone, findsOneWidget);
    expect(tester.widget<TextField>(phone).controller?.text, isEmpty);

    await tester.enterText(phone, '123');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid 9-digit Saudi mobile number starting with 5.'),
      findsOneWidget,
    );

    await tester.enterText(phone, '0500000000');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.textContaining('No projects are registered'), findsOneWidget);

    await tester.enterText(phone, '٠٥٥١٢٣٤٥٦٧');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await pumpCodeFrame(tester);

    final code = find.byType(Pinput);
    final editable = find.descendant(
      of: code,
      matching: find.byType(EditableText),
    );
    expect(code, findsOneWidget);
    expect(find.textContaining('+966 551234567'), findsOneWidget);

    final verify = find.text('Verify and sign in');
    await tester.ensureVisible(verify);
    await tester.tap(verify);
    await pumpCodeFrame(tester);
    expect(find.text('Code must be exactly 4 digits'), findsOneWidget);

    await tester.enterText(editable, '0000');
    await pumpCodeFrame(tester);
    expect(find.text('Incorrect verification code'), findsOneWidget);
    expect(tester.widget<Pinput>(code).controller?.text, isEmpty);

    await tester.enterText(editable, '١٢٣٤');
    await tester.pumpAndSettle();
    expect(find.text('Projects destination'), findsOneWidget);
  });

  testWidgets('countdown enables resend and back restores the entered phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(280, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openLogin(tester, const Locale('ar'));

    final phone = find.byType(TextField);
    final send = find.text('إرسال رمز التحقق');
    final resend = find.byKey(const Key('login_resend_code'));
    await tester.enterText(phone, '551234567');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await pumpCodeFrame(tester);
    expect(resend, findsNothing);

    await tester.pump(const Duration(seconds: 45));
    await pumpCodeFrame(tester);
    await tester.scrollUntilVisible(
      resend.hitTestable(),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(resend);
    await pumpCodeFrame(tester);
    expect(resend, findsNothing);

    final back = find.byKey(const Key('login_edit_phone'));
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(phone).controller?.text, '551234567');
    expect(tester.takeException(), isNull);
  });
}
