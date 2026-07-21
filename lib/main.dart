import 'dart:async';
import 'dart:io';

import 'package:flight_swap/core/theme/app_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
    debugPrintStack(stackTrace: details.stack);
  };
  ErrorWidget.builder = (details) => _StartupFallbackView(details: details);
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught zone error: $error');
    debugPrintStack(stackTrace: stack);
    return true;
  };

  // Never block app launch on Firebase — a hang here causes iOS white screen.
  unawaited(_initFirebaseSafely());

  try {
    HydratedBloc.storage = await _buildStorage().timeout(
      const Duration(seconds: 5),
    );
  } catch (e, stack) {
    debugPrint('🔥 HydratedBloc init error: $e');
    debugPrintStack(stackTrace: stack);
  }

  runApp(const CrewSwapApp());
}

Future<void> _initFirebaseSafely() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp().timeout(const Duration(seconds: 8));
    }

    if (kIsWeb) return;

    if (Platform.isIOS) {
      // Avoid awaiting APNs token on startup; it can hang without push capability.
      FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        debugPrint('🔥 FCM Device Token (iOS): $token');
      });
      return;
    }

    final token = await FirebaseMessaging.instance
        .getToken()
        .timeout(const Duration(seconds: 8));
    debugPrint('🔥 FCM Device Token: $token');
  } catch (e) {
    debugPrint('🔥 Firebase init error: $e');
  }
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
  const _StartupFallbackView({this.details});
  final FlutterErrorDetails? details;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFF02040A),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Text(
                'Something went wrong while starting the app.\n\n${details?.exceptionAsString() ?? ""}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppFonts.s16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
