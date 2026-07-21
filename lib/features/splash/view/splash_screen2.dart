import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/constants/app_assets.dart';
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
  Timer? _timer;
  bool _initialized = false;
  bool _disposed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Always leave splash even if video/APNs hangs.
    _timer = Timer(const Duration(seconds: 3), _goNext);
    _initVideo();
  }

  Future<void> _initVideo() async {
    final randomNum = Random().nextInt(17) + 1;
    final videoPath = 'assets/images/splash/$randomNum.mp4';

    final controller = VideoPlayerController.asset(videoPath);
    _controller = controller;
    try {
      await controller.initialize().timeout(const Duration(seconds: 2));
      if (!mounted || _disposed) return;

      controller.setLooping(false);
      await controller.play();
      if (!mounted || _disposed) return;
      setState(() => _initialized = true);
    } catch (e) {
      debugPrint('Video initialization failed: $e');
    }
  }

  void _goNext() {
    if (!mounted || _disposed || _navigated) return;
    _navigated = true;
    final hasToken = context.read<AuthRepository>().hasToken;
    context.go(hasToken ? RouteNames.flight : RouteNames.login);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.starryTop,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_initialized && _controller != null && !_disposed)
            LayoutBuilder(
              builder: (context, constraints) {
                final videoAspect = _controller!.value.aspectRatio;
                final screenAspect =
                    constraints.maxWidth / constraints.maxHeight;

                final double width;
                final double height;
                if (videoAspect > screenAspect) {
                  width = constraints.maxWidth;
                  height = width / videoAspect;
                } else {
                  height = constraints.maxHeight;
                  width = height * videoAspect;
                }

                return Center(
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: VideoPlayer(_controller!),
                  ),
                );
              },
            )
          else
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppAssets.logo,
                    height: 96,
                    color: Colors.white,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.flight_takeoff,
                      color: Colors.white,
                      size: 72,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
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
        ],
      ),
    );
  }
}
