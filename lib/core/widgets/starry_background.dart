import 'dart:math';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
class StarryBackground extends StatelessWidget {
  const StarryBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.starryTop,
            AppColors.starryMid,
            AppColors.starryBottom,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: StarryPainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class StarryPainter extends CustomPainter {
  final int starCount;
  final int seed;

  StarryPainter({this.starCount = 100, this.seed = 42});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(seed);
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < starCount; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final radius = rand.nextDouble() * 1.5;
      final opacity = rand.nextDouble() * 0.7 + 0.3; 

      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
