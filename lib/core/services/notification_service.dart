import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _local.initialize(settings: settings);

      final ready = await _ensureFirebaseReady();
      if (!ready) return;

      await FirebaseMessaging.instance.requestPermission();
    } catch (_) {
      // Notifications are non-blocking. If setup fails, keep app startup alive.
    }
  }

  Future<String?> getToken() async {
    try {
      final ready = await _ensureFirebaseReady();
      if (!ready) return null;
      return FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  Future<void> showForeground(RemoteMessage message) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'crew_swap',
        PlatformDispatcher.instance.locale.languageCode.toLowerCase() == 'ar'
            ? 'إشعارات كرو سواب'
            : 'CrewSwap Notifications',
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

  Future<bool> _ensureFirebaseReady() async {
    if (Firebase.apps.isNotEmpty) return true;

    try {
      await Firebase.initializeApp();
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
