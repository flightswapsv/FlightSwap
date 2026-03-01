import 'package:flutter/material.dart';

class BannerToast extends StatelessWidget {
  final String text;
  final Color color;
  final bool visible;

  const BannerToast({
    super.key,
    required this.text,
    required this.color,
    required this.visible,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 250),
      offset: visible ? Offset.zero : const Offset(0, 1.2),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: visible ? 1 : 0,
        child: Container(
          height: 44,
          width: double.infinity,
          color: color,
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}