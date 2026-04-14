import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/repositories/auth_repository.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
    Timer(const Duration(seconds: 3), _goNext);
  }

  Future<void> _initVideo() async {
    final randomNum = Random().nextInt(17) + 1;
    final controller = VideoPlayerController.asset(
      'assets/images/splash/$randomNum.mp4',
    );
    _controller = controller;

    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() => _initialized = true);
      controller.setLooping(true);
      controller.play();
    } catch (e) {
      debugPrint('Splash video failed: $e');
    }
  }

  void _goNext() {
    if (!mounted || _navigated) return;
    _navigated = true;
    final hasToken = context.read<AuthRepository>().hasToken;
    context.go(hasToken ? RouteNames.flight : RouteNames.login);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : Colors.black,
      body: _initialized && _controller != null
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
