import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  StreamSubscription<String>? _tokenRefreshSubscription;

  Future<void> initialize() async {
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _local.initialize(settings: settings);

      final ready = await _ensureFirebaseReady();
      if (!ready) return;

      await FirebaseMessaging.instance.requestPermission();


      _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((token) {

        print('🔥 FCM Token Refreshed: $token');
      });
    } catch (_) {

    }
  }

  void onTokenRefresh(Function(String token) callback) {
    _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((token) {

      print('🔥 FCM Token Refreshed: $token');
      callback(token);
    });
  }

  void dispose() {
    _tokenRefreshSubscription?.cancel();
  }

  Future<String?> getToken() async {

    print('🔥 getToken() called');
    try {
      final ready = await _ensureFirebaseReady();

      print('🔥 Firebase ready: $ready');
      if (!ready) return null;


      String? token = await FirebaseMessaging.instance.getToken();


      if (token == null) {

        print('🔥 Token is null, retrying after delay...');
        await Future.delayed(const Duration(seconds: 2));
        token = await FirebaseMessaging.instance.getToken();
      }

      if (token != null) {

        print('🔥 FCM Device Token: $token');
      } else {

        print('🔥 FCM Device Token is still null after retry');
      }
      return token;
    } catch (e) {

      print('🔥 FCM getToken error: $e');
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
