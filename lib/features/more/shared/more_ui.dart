import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class MoreUi {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      isDark(context) ? AppColors.darkBackground : const Color(0xFFF3F3F3);

  static Color card(BuildContext context) =>
      isDark(context) ? Colors.black : const Color(0xFFF3F3F3);

  static Color divider(BuildContext context) =>
      isDark(context) ? const Color(0xFF1F1F1F) : const Color(0xFFDCDCDC);

  static Color text(BuildContext context) =>
      isDark(context) ? Colors.white : AppColors.primary;

  static Color secondaryText(BuildContext context) =>
      isDark(context) ? Colors.white70 : AppColors.primary;

  static Color muted(BuildContext context) =>
      isDark(context) ? const Color(0xFFB7B7B7) : const Color(0xFF8E97A6);

  static Color bubble(BuildContext context) =>
      isDark(context) ? const Color(0xFF173B77) : const Color(0xFF6E9BE5);

  static PreferredSizeWidget simpleAppBar(
    BuildContext context, {
    required String title,
    List<Widget>? actions,
    IconData backIcon = Icons.arrow_back_ios_new,
  }) {
    return AppBar(
      backgroundColor: bg(context),
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: Icon(backIcon, color: text(context)),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark(context) ? Colors.white : AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
      actions: actions,
    );
  }
}
