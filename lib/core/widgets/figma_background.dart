import 'package:flutter/material.dart';
import 'starry_background.dart';

class FigmaBackground extends StatelessWidget {
  const FigmaBackground({
    super.key,
    required this.child,
    this.safeArea = true,
  });

  final Widget child;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: safeArea ? SafeArea(child: child) : child,
    );
  }
}
