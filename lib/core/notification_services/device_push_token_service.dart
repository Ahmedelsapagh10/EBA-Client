import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:gms_check/gms_check.dart';

import '../initialization/app_initializer.dart';
import '../preferences/preferences.dart';
import 'huawei_push_token_service.dart';

class DevicePushTokenService {
  DevicePushTokenService({
    GmsCheck? gmsCheck,
    HuaweiPushTokenService? huaweiPushTokenService,
  }) : _gmsCheck = gmsCheck ?? GmsCheck(),
       _huaweiPushTokenService =
           huaweiPushTokenService ?? HuaweiPushTokenService();

  static const String android = 'android';
  static const String huawei = 'huawei';
  static const String ios = 'ios';

  final GmsCheck _gmsCheck;
  final HuaweiPushTokenService _huaweiPushTokenService;

  Future<bool> _isGmsAvailable() async {
    try {
      final available = await _gmsCheck.checkGmsAvailability().timeout(
        const Duration(seconds: 2),
      );
      return available ?? true;
    } catch (error) {
      log('GMS availability check failed ($error)');
      return true;
    }
  }

  Future<bool> isHuawei() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    return !(await _isGmsAvailable());
  }

  Future<String> getDeviceType() async {
    if (kIsWeb) return android;
    if (Platform.isIOS) return ios;
    if (Platform.isAndroid) {
      return (await isHuawei()) ? huawei : android;
    }
    return android;
  }

  Future<String> getDeviceToken() async {
    final cached = await Preferences.instance.getDeviceToken();
    if (cached.isNotEmpty) return cached;
    if (kIsWeb) return '';

    final token = await _fetchPlatformToken();
    if (token.isNotEmpty) {
      await Preferences.instance.setDeviceToken(token);
    }
    return token;
  }

  Future<String> _fetchPlatformToken() async {
    if (Platform.isAndroid && await isHuawei()) {
      return _huaweiPushTokenService.getToken();
    }
    if (!isFirebaseInitialized) return '';
    try {
      return (await FirebaseMessaging.instance.getToken()) ?? '';
    } catch (error) {
      log('FCM token retrieval failed ($error)');
      return '';
    }
  }
}
