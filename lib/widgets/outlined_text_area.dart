import 'package:flutter/material.dart';

class OutlinedTextArea extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final double height;

  const OutlinedTextArea({
    super.key,
    required this.controller,
    required this.hint,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    const line = Color(0xFF2B4EA1);

    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.all(14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: line, width: 1.4),
          ),
        ),
      ),
    );
  }
}