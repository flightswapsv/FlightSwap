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
  Timer? _timer;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
    _timer = Timer(const Duration(seconds: 2), _goNext);
  }

  Future<void> _initVideo() async {
    final randomNum = Random().nextInt(17) + 1;
    final videoPath = 'assets/images/splash/$randomNum.mp4';
    
    _controller = VideoPlayerController.asset(videoPath);
    try {
      await _controller!.initialize();
      if (!mounted) return;
      
      setState(() {
        _initialized = true;
      });
      _controller!.play();
      _controller!.setLooping(false);
    } catch (e) {
      debugPrint('Video initialization failed: $e');
    }
  }

  void _goNext() {
    if (!mounted) return;
    final hasToken = context.read<AuthRepository>().hasToken;
    context.go(hasToken ? RouteNames.flight : RouteNames.login);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_initialized && _controller != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            )
          else
            Container(
              color: isDark ? AppColors.darkBackground : Colors.white,
              child: Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 180,
                  fit: BoxFit.contain,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
