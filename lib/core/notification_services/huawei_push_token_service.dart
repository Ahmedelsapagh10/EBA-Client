import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:huawei_push/huawei_push.dart';

class HuaweiPushTokenService {
  HuaweiPushTokenService._();

  static final HuaweiPushTokenService _instance = HuaweiPushTokenService._();

  factory HuaweiPushTokenService() => _instance;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  Future<String> getToken() async {
    if (kIsWeb || !Platform.isAndroid) return '';
    StreamSubscription<String>? sub;
    try {
      final completer = Completer<String>();
      sub = Push.getTokenStream.listen(
        (token) {
          log('HuaweiPush: Token received');
          if (!completer.isCompleted) completer.complete(token);
          sub?.cancel();
        },
        onError: (Object error) {
          log('HuaweiPush: Token error ($error)');
          if (!completer.isCompleted) completer.complete('');
          sub?.cancel();
        },
      );

      // Empty string uses the default Huawei App ID from agconnect-services.json.
      Push.getToken('');

      return await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          log('HuaweiPush: Token request timed out');
          sub?.cancel();
          return '';
        },
      );
    } catch (error) {
      await sub?.cancel();
      log('HuaweiPush: Exception getting token ($error)');
      return '';
    }
  }

  void listenForTokenRefresh(void Function(String token) onToken) {
    if (kIsWeb || !Platform.isAndroid) return;
    final sub = Push.getTokenStream.listen(
      (token) {
        log('HuaweiPush: Token refreshed');
        onToken(token);
      },
      onError: (Object error) =>
          log('HuaweiPush: Token refresh error ($error)'),
    );
    _subscriptions.add(sub);
  }

  void listenForMessages(void Function(RemoteMessage message) onMessage) {
    if (kIsWeb || !Platform.isAndroid) return;
    final sub = Push.onMessageReceivedStream.listen((message) {
      log('HuaweiPush: Message received (${message.messageId})');
      onMessage(message);
    }, onError: (Object error) => log('HuaweiPush: Message error ($error)'));
    _subscriptions.add(sub);
  }

  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }
}
