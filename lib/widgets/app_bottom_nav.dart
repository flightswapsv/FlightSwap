import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  void _handleTap(int i) {
    HapticFeedback.selectionClick();
    onTap(i);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final barBg = isDark ? AppColors.navBgDark : const Color(0xFFE6E6E6);
    final pillBg = isDark ? AppColors.navPillDark : Colors.white;
    final activeIcon = isDark ? AppColors.navIconActiveDark : const Color(0xFF3C5A86);
    final inactiveIcon = isDark ? AppColors.navIconDark : const Color(0x993C5A86);
    final pillText = isDark ? AppColors.navIconActiveDark : const Color(0xFF3C5A86);

    return SafeArea(
      top: false,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
                label: "Profile",
                selected: currentIndex == 0,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _handleTap(0),
              ),
              _PillOrIcon(
                icon: Icons.flight,
                label: "Flight",
                selected: currentIndex == 1,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _handleTap(1),
              ),
              _PillOrIcon(
                icon: Icons.chat_bubble_outline,
                label: "Chat",
                selected: currentIndex == 2,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _handleTap(2),
              ),
              _PillOrIcon(
                icon: Icons.swap_horiz,
                label: "Confirm",
                selected: currentIndex == 3,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _handleTap(3),
              ),
              _PillOrIcon(
                icon: Icons.menu,
                label: "More",
                selected: currentIndex == 4,
                pillBg: pillBg,
                pillText: pillText,
                activeIcon: activeIcon,
                inactiveIcon: inactiveIcon,
                onTap: () => _handleTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillOrIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color pillBg;
  final Color pillText;
  final Color activeIcon;
  final Color inactiveIcon;
  final VoidCallback onTap;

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

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: selected
          ? InkWell(
        key: ValueKey("${label}_pill"),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: activeIcon),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(color: pillText, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      )
          : IconButton(
        key: ValueKey("${label}_icon"),
        onPressed: onTap,
        icon: Icon(icon, color: inactiveIcon, size: 26),
        splashRadius: 22,
      ),
    );
  }
}