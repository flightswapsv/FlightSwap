import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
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
  static const _splashAssetCount = 17;

  VideoPlayerController? _controller;
  Timer? _timer;
  VoidCallback? _videoListener;
  bool _videoVisible = false;
  bool _disposed = false;
  bool _navigated = false;
  late final int _splashIndex;
  late final String _imagePath;

  bool get _useStaticSplash => kIsWeb || (!kIsWeb && Platform.isIOS);

  @override
  void initState() {
    super.initState();
    _splashIndex = Random().nextInt(_splashAssetCount) + 1;
    _imagePath = 'assets/images/splash/$_splashIndex.jpeg';
    _timer = Timer(const Duration(seconds: 3), _goNext);
    if (_useStaticSplash) {
      return;
    }
    unawaited(_initVideo());
  }

  Future<void> _initVideo() async {
    final videoPath = 'assets/images/splash/$_splashIndex.mp4';
    final controller = VideoPlayerController.asset(videoPath);
    _controller = controller;

    void onVideoUpdate() {
      if (!mounted || _disposed) return;
      final value = controller.value;
      final shouldShow =
          value.isInitialized && value.isPlaying && value.size.width > 0;
      if (shouldShow != _videoVisible) {
        setState(() => _videoVisible = shouldShow);
      }
    }

    _videoListener = onVideoUpdate;
    controller.addListener(onVideoUpdate);

    try {
      await controller.initialize().timeout(const Duration(seconds: 2));
      if (!mounted || _disposed) return;
      controller.setLooping(false);
      await controller.play();
      onVideoUpdate();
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
    final controller = _controller;
    final listener = _videoListener;
    if (controller != null && listener != null) {
      controller.removeListener(listener);
    }
    controller?.pause();
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.starryTop,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _imagePath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.starryTop,
            ),
          ),
          if (!_useStaticSplash &&
              _videoVisible &&
              _controller != null &&
              !_disposed)
            _SplashVideoLayer(controller: _controller!),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Color(0x33000000),
                  Color(0x99000000),
                ],
              ),
            ),
          ),
          const _SplashBranding(),
        ],
      ),
    );
  }
}

class _SplashVideoLayer extends StatelessWidget {
  const _SplashVideoLayer({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final videoAspect = controller.value.aspectRatio;
        final screenAspect = constraints.maxWidth / constraints.maxHeight;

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
            child: VideoPlayer(controller),
          ),
        );
      },
    );
  }
}

class _SplashBranding extends StatelessWidget {
  const _SplashBranding();

  @override
  Widget build(BuildContext context) {
    return Center(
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
    );
  }
}
