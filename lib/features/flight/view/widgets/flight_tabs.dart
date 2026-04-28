import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../cubit/flight_state.dart';

class FlightTabs extends StatelessWidget {
  const FlightTabs({super.key, required this.currentTab, required this.onChanged});

  final FlightTab currentTab;
  final ValueChanged<FlightTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF555555) : const Color(0xFFD9DCE3);
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          _TabButton(
            label: context.tr('myTrips'),
            selected: currentTab == FlightTab.mine,
            onTap: () => onChanged(FlightTab.mine),
          ),
          _TabButton(
            label: context.tr('browse'),
            selected: currentTab == FlightTab.browse,
            onTap: () => onChanged(FlightTab.browse),
          ),
          _TabButton(
            label: context.tr('crew'),
            selected: currentTab == FlightTab.crew,
            onTap: () => onChanged(FlightTab.crew),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : isDark ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: AppFonts.s15,
            ),
          ),
        ),
      ),
    );
  }
}
