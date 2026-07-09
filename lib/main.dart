import 'dart:io';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    if (!kIsWeb && Platform.isIOS) {
      FirebaseMessaging.instance.onTokenRefresh.first.then((token) {

        print('🔥 FCM Device Token (iOS): $token');
      });
    } else {
      final token = await FirebaseMessaging.instance.getToken();

      print('🔥 FCM Device Token: $token');
    }
  } catch (e) {

    print('🔥 Firebase init error: $e');
  }
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
    debugPrintStack(stackTrace: details.stack);
  };
  ErrorWidget.builder = (details) => const _StartupFallbackView();
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught zone error: $error');
    debugPrintStack(stackTrace: stack);
    return true;
  };
  HydratedBloc.storage = await _buildStorage();
  runApp(const CrewSwapApp());
}

Future<Storage> _buildStorage() async {
  if (kIsWeb) {
    return HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory.web,
    );
  }
  final storageDirectory = await getApplicationDocumentsDirectory();

  return HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(storageDirectory.path),
  );
}

class _StartupFallbackView extends StatelessWidget {
  const _StartupFallbackView();

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Colors.white,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Something went wrong while starting the app.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black87,
                fontSize: AppFonts.s16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
