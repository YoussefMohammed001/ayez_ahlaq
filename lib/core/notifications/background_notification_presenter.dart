import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class BackgroundNotificationPresenter {
  const BackgroundNotificationPresenter._();

  static const String _channelId = 'high_importance_channel';

  static bool shouldPresent(RemoteMessage message) {
    if (message.notification != null) return false;
    return _text(message, 'title') != null || _text(message, 'body') != null;
  }

  static Future<void> present(RemoteMessage message) async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await plugin.show(
      message.hashCode,
      _text(message, 'title') ?? '',
      _text(message, 'body') ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'High Importance Notifications',
          icon: '@drawable/ic_notification',
          importance: Importance.high,
          priority: Priority.max,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static String? _text(RemoteMessage message, String key) {
    final value = message.data[key]?.toString();
    return value == null || value.isEmpty ? null : value;
  }
}
