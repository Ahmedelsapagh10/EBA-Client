import 'package:eba_client/core/notification_services/notification_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('startup continues if Android rejects the notification icon', (
    tester,
  ) async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    String? requestedIcon;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      expect(call.method, 'initialize');
      requestedIcon = call.arguments['defaultIcon'] as String;
      throw PlatformException(code: 'invalid_icon');
    });

    await NotificationService().initialize();

    expect(requestedIcon, '@mipmap/launcher_icon');
  });
}
