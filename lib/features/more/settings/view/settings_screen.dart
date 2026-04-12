import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../shared/more_ui.dart';

class MoreSettingsScreen extends StatelessWidget {
  const MoreSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeCubit>().state;
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: context.tr('settings')),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          children: [
            _SettingTile(
              title: context.tr('darkMode'),
              selected: mode == ThemeMode.dark,
              onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.dark),
            ),
            _SettingTile(
              title: context.tr('lightMode'),
              selected: mode == ThemeMode.light,
              onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.light),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: MoreUi.divider(context))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: AppFonts.s15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            // ignore: deprecated_member_use
            Radio<bool>(
              value: true,
              groupValue: selected,
              onChanged: (_) => onTap(),
              fillColor: WidgetStateProperty.resolveWith<Color>(
                    (_) => isDark ? Colors.white : Color(0xFF2F6FD8),
              ),
              activeColor: isDark ? Colors.white : Color(0xFF2F6FD8),
            ),
          ],
        ),
      ),
    );
  }
}
