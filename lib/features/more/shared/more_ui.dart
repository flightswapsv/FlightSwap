import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class MoreUi {
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) => Colors.transparent;

  static Color card(BuildContext context) => Colors.white.withValues(alpha: 0.2);

  static Color border(BuildContext context) => Colors.white.withValues(alpha: 0.2);

  static Color divider(BuildContext context) => Colors.white.withValues(alpha: 0.2);

  static Color text(BuildContext context) => Colors.white;

  static Color secondaryText(BuildContext context) => Colors.white.withValues(alpha: 0.85);

  static Color muted(BuildContext context) => Colors.white.withValues(alpha: 0.6);

  static Color bubble(BuildContext context) => Colors.white.withValues(alpha: 0.2);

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
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      actions: actions,
    );
  }
}
