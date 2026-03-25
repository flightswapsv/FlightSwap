import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../shared/more_ui.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final code = context.watch<LocaleCubit>().state.languageCode;
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: 'Language'),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          children: [
            _LanguageTile(
              title: 'English',
              selected: code == 'en',
              onTap: () => context.read<LocaleCubit>().setLocale('en'),
            ),
            _LanguageTile(
              title: 'عربي',
              selected: code == 'ar',
              onTap: () => context.read<LocaleCubit>().setLocale('ar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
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
