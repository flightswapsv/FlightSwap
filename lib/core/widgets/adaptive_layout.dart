import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../theme/app_theme.dart';

const double kLargeBreakpoint = 768.0;

bool isLargeScreen(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kLargeBreakpoint;

class AdaptiveBody extends StatelessWidget {
  const AdaptiveBody({
    super.key,
    required this.child,
    this.maxWidth = 700.0,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!isLargeScreen(context)) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(index, initialLocation: false);
  }

  @override
  Widget build(BuildContext context) {
    if (!isLargeScreen(context)) return navigationShell;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final railBg = isDark ? const Color(0xFF111111) : Colors.white;
    final selectedColor = AppColors.primary;
    final unselectedColor = isDark ? Colors.white60 : AppColors.primary.withValues(alpha: 0.5);

    final rail = Container(
      decoration: BoxDecoration(
        color: railBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: NavigationRail(
        backgroundColor: railBg,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(color: selectedColor),
        unselectedIconTheme: IconThemeData(color: unselectedColor),
        selectedLabelTextStyle: TextStyle(
          color: selectedColor,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: unselectedColor,
          fontSize: 12,
        ),
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        destinations: [
          NavigationRailDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: Text(context.tr('profile')),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.flight_outlined),
            selectedIcon: const Icon(Icons.flight),
            label: Text(context.tr('flight')),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: Text(context.tr('chat')),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.swap_horiz_outlined),
            selectedIcon: const Icon(Icons.swap_horiz),
            label: Text(context.tr('history')),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.menu_outlined),
            selectedIcon: const Icon(Icons.menu),
            label: Text(context.tr('more')),
          ),
        ],
      ),
    );

    return Scaffold(
      body: Row(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        children: [
          rail,
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
