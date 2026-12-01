import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MySecureStorage {
  static final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String isDark = "isDark";

  static Future<bool> getIsDark() async {
    String? value = await _secureStorage.read(key: isDark);
    return value == "true";
  }

  static Future<void> setIsDark(bool value) async {
    await _secureStorage.write(key: isDark, value: value.toString());
  }
}
