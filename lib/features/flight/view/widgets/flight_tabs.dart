import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../cubit/flight_state.dart';

class FlightTabs extends StatelessWidget {
  const FlightTabs({super.key, required this.currentTab, required this.onChanged});

  final FlightTab currentTab;
  final ValueChanged<FlightTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.2),
      ),
      child: Row(
        children: [
          _TabButton(
            label: context.tr('roster'),
            selected: currentTab == FlightTab.roster,
            onTap: () => onChanged(FlightTab.roster),
          ),
          _TabButton(
            label: context.tr('myTrips'), // "My swap"
            selected: currentTab == FlightTab.mine,
            onTap: () => onChanged(FlightTab.mine),
          ),
          _TabButton(
            label: context.tr('browse'), // "Brows"
            selected: currentTab == FlightTab.browse,
            onTap: () => onChanged(FlightTab.browse),
          ),
          _TabButton(
            label: context.tr('saved'), // "Saved"
            selected: currentTab == FlightTab.saved,
            onTap: () => onChanged(FlightTab.saved),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedColor = Colors.white;
    final unselectedColor = Colors.transparent;
    final selectedTextColor = const Color(0xFF2F6FD8);
    final unselectedTextColor = Colors.white;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: selected ? selectedColor : unselectedColor,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? selectedTextColor : unselectedTextColor,
              fontWeight: selected ? FontWeight.bold : FontWeight.w600,
              fontSize: AppFonts.s13,
            ),
          ),
        ),
      ),
    );
  }
}
