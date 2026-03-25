import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
      appBar: MoreUi.simpleAppBar(context, title: 'Settings'),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          children: [
            _SettingTile(
              title: 'Dark Mode',
              selected: mode == ThemeMode.dark,
              onTap: () => context.read<ThemeCubit>().setTheme(ThemeMode.dark),
            ),
            _SettingTile(
              title: 'Light Mode',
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
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Radio<bool>(
              value: true,
              groupValue: selected,
              onChanged: (_) => onTap(),
              activeColor: const Color(0xFF2F6FD8),
            ),
          ],
        ),
      ),
    );
  }
}
