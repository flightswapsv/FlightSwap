import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_fonts.dart';

class FlightSearchBar extends StatelessWidget {
  const FlightSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onSearchPressed,
  });
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSearchPressed;

  @override
  Widget build(BuildContext context) {
    // Reverting to Dark Glass theme to match the starry background
    final bgColor = const Color(0xFF020914).withValues(alpha: 0.6);
    final borderColor = const Color(0xFF2F6FD8).withValues(alpha: 0.5);
    final iconColor = Colors.white70;
    final textColor = Colors.white;
    final hintColor = Colors.white38;
    final highlightBlue = const Color(0xFF00C4FF); // Bright Cyan for Search

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(
            Icons.search,
            color: iconColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(color: textColor, fontSize: 13),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: hintColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Search Button (Outline cyan button)
          Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: InkWell(
              onTap: onSearchPressed ?? () => FocusScope.of(context).unfocus(),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: highlightBlue.withValues(alpha: 0.1),
                  border: Border.all(color: highlightBlue, width: 1.2),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Search',
                  style: TextStyle(
                    color: highlightBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
