import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../router/route_names.dart';
import 'adaptive_layout.dart';

enum AppNavItem { profile, flight, chat, favorite, more }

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
      case AppNavItem.favorite:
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
      case AppNavItem.favorite:
        context.go(RouteNames.favorite);
        break;
      case AppNavItem.more:
        context.go(RouteNames.more);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLargeScreen(context)) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          clipBehavior: Clip.hardEdge,
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF1E6BAA).withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF00C4FF).withValues(alpha: 0.3), width: 1.0),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                color: Colors.black.withValues(alpha: 0.3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _NavBarItem(
                icon: Icons.person_outline,
                selectedIcon: Icons.person,
                label: context.tr('profile') == 'profile' ? 'Profile' : context.tr('profile'),
                selected: currentItem == AppNavItem.profile,
                onTap: () => _onTap(context, AppNavItem.profile),
              ),
              _NavBarItem(
                icon: Icons.flight_outlined,
                selectedIcon: Icons.flight,
                label: context.tr('flight') == 'flight' ? 'Flight' : context.tr('flight'),
                selected: currentItem == AppNavItem.flight,
                onTap: () => _onTap(context, AppNavItem.flight),
              ),
              _NavBarItem(
                icon: Icons.chat_bubble_outline,
                selectedIcon: Icons.chat_bubble,
                label: context.tr('chat') == 'chat' ? 'Chat' : context.tr('chat'),
                selected: currentItem == AppNavItem.chat,
                onTap: () => _onTap(context, AppNavItem.chat),
              ),
              _NavBarItem(
                icon: Icons.people_outline,
                selectedIcon: Icons.people,
                label: context.tr('crew') == 'crew' ? 'Crew' : context.tr('crew'),
                selected: currentItem == AppNavItem.favorite,
                onTap: () => _onTap(context, AppNavItem.favorite),
              ),
              _NavBarItem(
                icon: Icons.menu,
                selectedIcon: Icons.menu_open,
                label: context.tr('more') == 'more' ? 'More' : context.tr('more'),
                selected: currentItem == AppNavItem.more,
                onTap: () => _onTap(context, AppNavItem.more),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeBgColor = const Color(0xFF3B78E7); 
    final activeIconColor = Colors.white;
    final inactiveColor = Colors.white;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: selected ? 48 : 40,
        height: selected ? 48 : 40,
        decoration: BoxDecoration(
          color: selected ? activeBgColor : Colors.transparent,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              color: selected ? activeIconColor : inactiveColor,
              size: selected ? 20 : 18, 
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                color: selected ? activeIconColor : inactiveColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
