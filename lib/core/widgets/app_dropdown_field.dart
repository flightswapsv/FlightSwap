import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';
import '../theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import 'app_bottom_sheet_selector.dart';

class AppDropdownField extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.hintText,
    required this.items,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String hintText;
  final List<String> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled
          ? () async {
              final result = await AppBottomSheetSelector.showSingle<String>(
                context: context,
                title: hintText,
                items: items,
                itemLabelBuilder: (item) => item,
                initialValue: value,
              );
              if (result != null) {
                onChanged(result);
              }
            }
          : null,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E283E).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? hintText,
                style: TextStyle(
                  color: value == null
                      ? Colors.white.withValues(alpha: 0.5)
                      : Colors.white,
                  fontSize: AppFonts.s15,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class AppMultiDropdownField extends StatelessWidget {
  const AppMultiDropdownField({
    super.key,
    required this.hintText,
    required this.items,
    required this.values,
    required this.onChanged,
    this.enabled = true,
  });

  final String hintText;
  final List<String> items;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled
          ? () async {
              final result = await AppBottomSheetSelector.showMulti<String>(
                context: context,
                title: hintText,
                items: items,
                itemLabelBuilder: (item) => item,
                initialValues: values,
              );
              if (result != null) {
                onChanged(result);
              }
            }
          : null,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E283E).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                values.isEmpty ? hintText : values.join(', '),
                style: TextStyle(
                  color: values.isEmpty
                      ? Colors.white.withValues(alpha: 0.5)
                      : Colors.white,
                  fontSize: AppFonts.s15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

