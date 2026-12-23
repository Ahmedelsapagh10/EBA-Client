import 'dart:convert';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/login/data/model/login_model.dart';
import '../utils/app_strings.dart';

SharedPreferences? prefs;
FlutterSecureStorage? secureStorage;

class Preferences {
  static final Preferences instance = Preferences._internal();

  Preferences._internal();

  factory Preferences() => instance;

  static const _userKey = 'user';
  static const _deviceTokenKey = 'device_token';

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  /// Persist authenticated user securely.
  Future<void> saveUserModel(LoginModel model) async {
    final storage = secureStorage;
    if (storage == null) return;
    try {
      await storage.write(key: _userKey, value: jsonEncode(model.toJson()));
    } on PlatformException {
      // Ignore secure-storage platform errors during teardown/tests.
    }
  }

  /// Retrieve user securely.
  Future<LoginModel> getUserModel() async {
    final storage = secureStorage;
    if (storage == null) return const LoginModel();
    try {
      final jsonData = await storage.read(key: _userKey);
      if (jsonData == null || jsonData.isEmpty) return const LoginModel();
      final decoded = jsonDecode(jsonData);
      if (decoded is Map<String, dynamic>) {
        return LoginModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return LoginModel.fromJson(Map<String, dynamic>.from(decoded));
      }
      return const LoginModel();
    } on FormatException {
      return const LoginModel();
    } on PlatformException {
      return const LoginModel();
    }
  }

  Future<bool> clearUser() async {
    final storage = secureStorage;
    if (storage == null) return true;
    try {
      await storage.delete(key: _userKey);
      return true;
    } on PlatformException {
      return false;
    }
  }

  /// Get app language using SharedPreferences.
  Future<String> getSavedLang() async {
    return prefs?.getString(AppStrings.locale) ?? 'ar';
  }

  Future<String> getDeviceToken() async {
    return prefs?.getString(_deviceTokenKey) ?? '';
  }

  Future<void> setDeviceToken(String token) async {
    final storage = prefs ?? await SharedPreferences.getInstance();
    prefs = storage;
    await storage.setString(_deviceTokenKey, token);
  }
}
