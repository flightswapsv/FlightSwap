import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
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
        iOS: DarwinInitializationSettings(),
      );
      await _local.initialize(settings: settings);

      final ready = await _ensureFirebaseReady()
          .timeout(const Duration(seconds: 5), onTimeout: () => false);
      if (!ready) return;

      await FirebaseMessaging.instance
          .requestPermission()
          .timeout(const Duration(seconds: 8));

      _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription =
          FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        debugPrint('🔥 FCM Token Refreshed: $token');
      });
    } catch (_) {}
  }

  void onTokenRefresh(Function(String token) callback) {
    _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((token) {

      debugPrint('🔥 FCM Token Refreshed: $token');
      callback(token);
    });
  }

  void dispose() {
    _tokenRefreshSubscription?.cancel();
  }

  Future<String?> getToken() async {
    debugPrint('🔥 getToken() called');

    // On iOS, getToken() can hang indefinitely when APNs is misconfigured.
    // Rely on onTokenRefresh instead and return null immediately.
    if (!kIsWeb && Platform.isIOS) {
      debugPrint('🔥 iOS: skipping direct getToken(), relying on onTokenRefresh');
      return null;
    }

    try {
      final ready = await _ensureFirebaseReady()
          .timeout(const Duration(seconds: 5), onTimeout: () => false);

      debugPrint('🔥 Firebase ready: $ready');
      if (!ready) return null;

      String? token = await FirebaseMessaging.instance
          .getToken()
          .timeout(const Duration(seconds: 8));

      if (token == null) {
        debugPrint('🔥 Token is null, retrying after delay...');
        await Future.delayed(const Duration(seconds: 2));
        token = await FirebaseMessaging.instance
            .getToken()
            .timeout(const Duration(seconds: 8));
      }

      if (token != null) {
        debugPrint('🔥 FCM Device Token: $token');
      } else {
        debugPrint('🔥 FCM Device Token is still null after retry');
      }
      return token;
    } catch (e) {
      debugPrint('🔥 FCM getToken error: $e');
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
      await Firebase.initializeApp().timeout(const Duration(seconds: 5));
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
