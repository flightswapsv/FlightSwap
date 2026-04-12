import 'dart:io';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  final storageDirectory = Directory(
    '${Directory.systemTemp.path}/crew_swap_hydrated_storage',
  );

  if (!storageDirectory.existsSync()) {
    storageDirectory.createSync(recursive: true);
  }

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
