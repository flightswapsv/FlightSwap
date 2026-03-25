import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/route_names.dart';
import '../theme/app_theme.dart';

enum AppNavItem { profile, flight, chat, history, more }

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentItem});

  final AppNavItem currentItem;

  void _onTap(BuildContext context, AppNavItem item) {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final barBg = isDark ? const Color(0xFF111111) : Colors.white;
    final pillBg = AppColors.primary;
    final pillText = Colors.white;
    final activeIcon = Colors.white;
    final inactiveIcon = AppColors.primary;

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
                label: 'Profile',
                selected: currentItem == AppNavItem.profile,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.profile),
              ),
              _PillOrIcon(
                icon: Icons.flight,
                label: 'Flight',
                selected: currentItem == AppNavItem.flight,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.flight),
              ),
              _PillOrIcon(
                icon: Icons.chat_bubble,
                label: 'Chat',
                selected: currentItem == AppNavItem.chat,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.chat),
              ),
              _PillOrIcon(
                icon: Icons.swap_horiz,
                label: 'History',
                selected: currentItem == AppNavItem.history,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _onTap(context, AppNavItem.history),
              ),
              _PillOrIcon(
                icon: Icons.menu,
                label: 'More',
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
                        fontSize: 14,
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
