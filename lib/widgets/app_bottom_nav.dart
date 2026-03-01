import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _bg = Color(0xFFE6E6E6);
  static const _blue = Color(0xFF3C5A86);
  static const _inactive = Color(0x993C5A86);

  void _handleTap(int i) {
    HapticFeedback.selectionClick();
    onTap(i);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                blurRadius: 14,
                offset: Offset(0, 7),
                color: Color(0x22000000),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ProfileItem(
                icon: Icons.person,
                label: 'Profile',
                selected: currentIndex == 0,
                onTap: () => _handleTap(0),
              ),

              _IconItem(
                icon: Icons.flight,
                label: 'Flight',
                selected: currentIndex == 1,
                onTap: () => _handleTap(1),
              ),

              _IconItem(
                icon: Icons.chat_bubble_outline,
                label: 'Chat',
                selected: currentIndex == 2,
                onTap: () => _handleTap(2),
              ),

              _IconItem(
                icon: Icons.swap_horiz,
                label: 'Swap',
                selected: currentIndex == 3,
                onTap: () => _handleTap(3),
              ),

              _IconItem(
                icon: Icons.menu,
                label: 'Menu',
                selected: currentIndex == 4,
                onTap: () => _handleTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _blue = Color(0xFF3C5A86);
  static const _inactive = Color(0x993C5A86);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: selected
          ? InkWell(
        key: const ValueKey("profile_selected"),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: _blue),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: _blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      )
          : IconButton(
        key: const ValueKey("profile_unselected"),
        onPressed: onTap,
        icon: const Icon(Icons.person, color: _inactive, size: 26),
        splashRadius: 22,
      ),
    );
  }
}

class _IconItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _IconItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _blue = Color(0xFF3C5A86);
  static const _inactive = Color(0x993C5A86);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: selected
          ? InkWell(
        key: ValueKey(label),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: _blue),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: _blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      )
          : IconButton(
        key: ValueKey("${label}_icon"),
        onPressed: onTap,
        icon: Icon(icon, color: _inactive, size: 26),
        splashRadius: 22,
      ),
    );
  }
}