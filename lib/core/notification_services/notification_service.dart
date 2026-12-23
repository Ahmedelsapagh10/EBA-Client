import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart' show PlatformException;

import '../preferences/preferences.dart';
import '../initialization/app_initializer.dart';
import 'device_push_token_service.dart';
import 'huawei_push_token_service.dart';

class NotificationService {
  static const _androidIcon = '@mipmap/launcher_icon';
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final DevicePushTokenService _devicePushTokenService =
      DevicePushTokenService();
  final HuaweiPushTokenService _huaweiPushTokenService =
      HuaweiPushTokenService();

  /// Firebase Messaging Instance
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  /// Local Notifications Plugin
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  int _notificationCounter = 0;

  /// **Initialize Notifications**
  Future<void> initialize() async {
    if (!kIsWeb && await _devicePushTokenService.isHuawei()) {
      await _initializeHuaweiMessaging();
    } else if (isFirebaseInitialized) {
      await _initializeFirebaseMessaging();
    } else {
      log(
        "Skipping Firebase Messaging initialization as Firebase is not configured.",
      );
    }
    try {
      await _initializeLocalNotifications();
    } on PlatformException catch (error) {
      debugPrint('Local notification initialization failed (${error.code})');
    }
  }

  Future<void> _initializeHuaweiMessaging() async {
    await _devicePushTokenService.getDeviceToken();
    _huaweiPushTokenService.listenForTokenRefresh((token) {
      if (token.isNotEmpty) {
        Preferences.instance.setDeviceToken(token);
      }
    });
  }

  /// **Firebase Messaging Initialization**
  Future<void> _initializeFirebaseMessaging() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request notification permissions
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    log('User granted permission: ${settings.authorizationStatus}');

    FirebaseMessaging.onMessage.listen((message) {
      _showLocalNotification(
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        payload: jsonEncode(message.data), // message.data.toString(),
      );
    });
    _messaging.onTokenRefresh.listen((token) {
      if (token.isNotEmpty) {
        Preferences.instance.setDeviceToken(token);
      }
    });
    await _getToken();
  }

  /// **Handles Background Notifications**
  static Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    log("Background Message Received: ${message.notification?.title}");
  }

  /// **Fetches and Stores Push Token**
  Future<String?> _getToken() async {
    try {
      final token = await _devicePushTokenService.getDeviceToken();
      return token.isEmpty ? null : token;
    } catch (e) {
      log("Error getting token: $e");
      return null;
    }
  }

  /// **Local Notifications Initialization**
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings(_androidIcon);

    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    final InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(settings: initSettings);

    if (!kIsWeb && Platform.isAndroid) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }

    if (!kIsWeb && Platform.isIOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  /// **Shows a Local Notification**
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'your_channel_id_ataaby',
          'EBA Client',
          channelDescription: 'EBA Client notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: _androidIcon,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id: _notificationCounter++,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload,
    );
  }
}
