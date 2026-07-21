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
import 'core/constants/app_assets.dart';
import 'core/constants/feature_flags.dart';
import 'core/storage/in_memory_hydrated_storage.dart';
import 'core/theme/app_theme.dart';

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

  unawaited(_initFirebaseSafely());

  if (kHydratedDiskStorageEnabled) {
    runApp(const _ImmediateStartupShell());
    await _initDiskHydratedStorage();
  } else {
    HydratedBloc.storage = InMemoryHydratedStorage();
    debugPrint('Hydrated: using in-memory storage (disk disabled)');
  }

  runApp(const CrewSwapApp());
}

Future<void> _initDiskHydratedStorage() async {
  try {
    HydratedBloc.storage = await _buildStorage().timeout(
      const Duration(seconds: 8),
    );
  } catch (e) {
    debugPrint('Hydrated disk init failed, falling back to memory: $e');
    HydratedBloc.storage = InMemoryHydratedStorage();
  }
}

class _ImmediateStartupShell extends StatelessWidget {
  const _ImmediateStartupShell();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.starryTop,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image(
                image: AssetImage(AppAssets.logo),
                height: 96,
                color: Colors.white,
              ),
              SizedBox(height: 16),
              Text(
                'Flight Swap',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _initFirebaseSafely() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp().timeout(const Duration(seconds: 8));
    }

    if (kIsWeb) return;

    if (Platform.isIOS) {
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
