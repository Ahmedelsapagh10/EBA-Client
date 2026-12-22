import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/error/failures.dart';
import 'package:eba_client/features/forget_password/cubit/forget_password_cubit.dart';
import 'package:eba_client/features/forget_password/data/forget_password_repo.dart';
import 'package:eba_client/features/forget_password/data/model/forget_password_model.dart';
import 'package:eba_client/features/forget_password/screens/forgot_password_email_screen.dart';
import 'package:eba_client/features/forget_password/screens/forgot_password_reset_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _UnusedClient extends Fake implements BaseApiConsumer {}

class _RecoveryRepo extends ForgetPasswordRepo {
  _RecoveryRepo() : super(_UnusedClient());

  String? sentTo;
  (String, String, String, String)? reset;

  @override
  Future<Either<Failure, ForgetPasswordResponse>> sendCode(String email) async {
    sentTo = email;
    return Right(ForgetPasswordResponse(success: true, message: 'sent'));
  }

  @override
  Future<Either<Failure, ForgetPasswordResponse>> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    reset = (email, code, newPassword, confirmPassword);
    return Right(ForgetPasswordResponse(success: true, message: 'reset'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('recovery forms validate input and preserve route arguments', (
    tester,
  ) async {
    final repo = _RecoveryRepo();
    const email = 'tester@example.org';
    const code = '8910';
    const password = 'test password';
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('en'),
        saveLocale: false,
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: AppTheme.lightTheme,
            home: BlocProvider(
              create: (_) => ForgetPasswordCubit(repo),
              child: const ForgotPasswordEmailScreen(),
            ),
            routes: {
              Routes.forgotPasswordOtpRoute: (context) {
                final recipient =
                    ModalRoute.of(context)!.settings.arguments as String;
                return Scaffold(
                  body: TextButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      Routes.forgotPasswordResetRoute,
                      arguments: ForgotPasswordResetArgs(
                        email: recipient,
                        code: code,
                      ),
                    ),
                    child: Text(recipient),
                  ),
                );
              },
              Routes.forgotPasswordResetRoute: (_) => BlocProvider(
                create: (_) => ForgetPasswordCubit(repo),
                child: const ForgotPasswordResetScreen(),
              ),
              Routes.loginRoute: (_) =>
                  const Scaffold(body: Text('Login destination')),
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final send = find.text('Send Verification Code');
    await tap(find.text('Phone Number').first);
    expect(find.text('Enter your phone number'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '1012345678');
    final phoneSubmit = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Send Verification Code'),
    );
    expect(phoneSubmit.onPressed, isNull);
    expect(repo.sentTo, isNull);
    expect(
      find.text('Use your email address to recover your password.'),
      findsOneWidget,
    );
    await tap(find.text('Email Address').first);
    final emailField = find.byType(TextFormField);
    await tester.enterText(emailField, 'invalid');
    await tap(send);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(repo.sentTo, isNull);
    await tester.enterText(emailField, email);
    await tap(send);
    expect(repo.sentTo, email);
    expect(find.text('Verification code sent to your email.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tap(find.text(email));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, password);
    await tester.enterText(fields.last, 'different password');
    final submit = find.widgetWithText(ElevatedButton, 'Reset Password');
    await tap(submit);
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(repo.reset, isNull);

    await tester.enterText(fields.last, password);
    await tap(submit);
    expect(repo.reset, (email, code, password, password));
    expect(find.text('Login destination'), findsOneWidget);
  });
}
