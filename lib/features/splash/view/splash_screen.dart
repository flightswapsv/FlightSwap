import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/router/route_names.dart';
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

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final randomNum = Random().nextInt(17) + 1;
    final videoPath = 'assets/images/splash/$randomNum.mp4';

    _controller = VideoPlayerController.asset(videoPath);
    try {
      await _controller!.initialize();
      if (!mounted || _disposed) return;

      _controller!.setLooping(false);
      _controller!.play();

      setState(() => _initialized = true);

      _timer = Timer(const Duration(seconds: 3), _goNext);
    } catch (e) {
      debugPrint('Video initialization failed: $e');
      if (!_disposed) {
        _timer = Timer(const Duration(seconds: 3), _goNext);
      }
    }
  }

  void _goNext() {
    if (!mounted || _disposed) return;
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
      backgroundColor: Colors.transparent,
      body: _initialized && _controller != null && !_disposed
          ? LayoutBuilder(
              builder: (context, constraints) {
                final videoAspect = _controller!.value.aspectRatio;
                final screenAspect = constraints.maxWidth / constraints.maxHeight;

                double width, height;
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
          : const SizedBox.shrink(),
    );
  }
}
