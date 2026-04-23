import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../router/route_names.dart';
import '../theme/app_theme.dart';
import 'adaptive_layout.dart';

enum AppNavItem { profile, flight, chat, history, more }

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentItem});

  final AppNavItem currentItem;

  int _branchIndex(AppNavItem item) {
    switch (item) {
      case AppNavItem.profile:
        return 0;
      case AppNavItem.flight:
        return 1;
      case AppNavItem.chat:
        return 2;
      case AppNavItem.history:
        return 3;
      case AppNavItem.more:
        return 4;
    }
  }

  void _onTap(BuildContext context, AppNavItem item) {
    if (item == currentItem) return;

    final shellState = StatefulNavigationShell.maybeOf(context);
    if (shellState != null) {
      shellState.goBranch(_branchIndex(item), initialLocation: false);
      return;
    }

    switch (item) {
      case AppNavItem.profile:
        context.go(RouteNames.profile);
        break;
      case AppNavItem.flight:
        context.go(RouteNames.flight);
        break;
      case AppNavItem.chat:
        context.go(RouteNames.chatConversation);
        break;
      case AppNavItem.history:
        context.go(RouteNames.history);
        break;
      case AppNavItem.more:
        context.go(RouteNames.more);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLargeScreen(context)) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final barBg = isDark ? const Color(0xFF111111) : Colors.white;
    final pillBg = AppColors.primary;
    final pillText = Colors.white;
    final activeIcon = Colors.white;
    final inactiveIcon = isDark ? Colors.white : AppColors.primary;

    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 15),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            color: barBg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                blurRadius: 12,
                offset: Offset(0, 6),
                color: Color(0x22000000),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _PillOrIcon(
                icon: Icons.person,
                label: context.tr('profile'),
                selected: currentItem == AppNavItem.profile,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.profile),
              ),
              _PillOrIcon(
                icon: Icons.flight,
                label: context.tr('flight'),
                selected: currentItem == AppNavItem.flight,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.flight),
              ),
              _PillOrIcon(
                icon: Icons.chat_bubble,
                label: context.tr('chat'),
                selected: currentItem == AppNavItem.chat,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.chat),
              ),
              _PillOrIcon(
                icon: Icons.swap_horiz,
                label: context.tr('history'),
                selected: currentItem == AppNavItem.history,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.history),
              ),
              _PillOrIcon(
                icon: Icons.menu,
                label: context.tr('more'),
                selected: currentItem == AppNavItem.more,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.more),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillOrIcon extends StatelessWidget {
  const _PillOrIcon({
    required this.icon,
    required this.label,
    required this.selected,
    required this.pillBg,
    required this.pillText,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color pillBg;
  final Color pillText;
  final Color activeIcon;
  final Color inactiveIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            axis: Axis.horizontal,
            child: child,
          ),
        );
      },
      child: selected
          ? InkWell(
              key: ValueKey('${label}_pill'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(icon, color: activeIcon, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        color: pillText,
                        fontWeight: FontWeight.w800,
                        fontSize: AppFonts.s14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : IconButton(
              key: ValueKey('${label}_icon'),
              onPressed: onTap,
              icon: Icon(icon, color: inactiveIcon, size: 26),
              splashRadius: 22,
            ),
    );
  }
}
