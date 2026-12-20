import 'package:eba_client/main.dart' as app;
import 'package:flutter/foundation.dart';
import 'local_portfolio.dart';
import 'login.dart';

Future<void> main() async {
  if (!kDebugMode) {
    throw StateError('Internal entry point requires debug mode.');
  }
  final portfolio = LocalPortfolio();
  await app.startClient(
    login: InternalLogin(
      acceptAny: !const bool.fromEnvironment('EBA_STRICT_LOGIN'),
    ),
    projects: portfolio,
    requests: LocalRequests(portfolio),
  );
}
