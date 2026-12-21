import 'package:eba_client/main.dart' as app;
import 'package:flutter/foundation.dart';

Future<void> main() async {
  if (!kDebugMode) {
    throw StateError('Internal entry point requires debug mode.');
  }
  await app.main();
}
