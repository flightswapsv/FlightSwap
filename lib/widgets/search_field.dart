import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final border = isDark ? AppColors.lineDark : AppColors.lineLight;
    final fill = isDark ? AppColors.surfaceDark2 : Colors.white;
    final hintColor = isDark ? AppColors.textMutedDark : Colors.grey;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;

    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: hintColor),
          filled: true,
          fillColor: fill,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: border, width: 1.4),
          ),
        ),
      ),
    );
  }
}