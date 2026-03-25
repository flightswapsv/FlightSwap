import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _local.initialize(settings: settings);
    await FirebaseMessaging.instance.requestPermission();
  }

  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  Future<void> showForeground(RemoteMessage message) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'crew_swap',
        'CrewSwap Notifications',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
    await _local.show(
      id: message.hashCode,
      title: message.notification?.title,
      body: message.notification?.body,
      notificationDetails: details,
    );
  }
}
