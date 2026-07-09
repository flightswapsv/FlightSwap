import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/adaptive_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../shared/more_ui.dart';
import '../widgets/more_menu_tile.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07101E), // Dark background matching Figma
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 540,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Column(
              children: [
                MoreMenuTile(
                  title: context.tr('language'),
                  icon: Icons.translate,
                  onTap: () => _showLanguageBottomSheet(context),
                ),
                MoreMenuTile(
                  title: 'Notification', // context.tr('notification') if available
                  icon: Icons.notifications_none_outlined,
                  onTap: () {
                    context.push(RouteNames.notification);
                  },
                ),
                MoreMenuTile(
                  title: context.tr('support'),
                  icon: Icons.live_help_outlined,
                  badgeCount: '9', // Hardcoded as per Figma, connect to state later
                  onTap: () => context.push(RouteNames.moreSupport),
                ),
                MoreMenuTile(
                  title: context.tr('settings') == 'settings' ? 'Settings' : context.tr('settings'),
                  icon: Icons.settings_outlined,
                  onTap: () => context.push(RouteNames.moreSettings),
                ),
                MoreMenuTile(
                  title: context.tr('reports'),
                  icon: Icons.report_problem_outlined,
                  badgeCount: '9', // Hardcoded as per Figma, connect to state later
                  onTap: () => context.push(RouteNames.moreReports),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B2336),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final locCode = context.watch<LocaleCubit>().state.languageCode;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Language',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white, size: 22),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      context.read<LocaleCubit>().setLocale('en');
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'English',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            locCode == 'en' ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(color: Color(0xFF334155), height: 32),
                  GestureDetector(
                    onTap: () {
                      context.read<LocaleCubit>().setLocale('ar');
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'عربي',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            locCode == 'ar' ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
