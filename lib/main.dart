import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:future/ui/splash_screen.dart';
import 'core/api_client.dart';
import 'features/notifications/notification_service.dart';
import 'ui/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // await NotificationService.init();
  await ApiClient.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}