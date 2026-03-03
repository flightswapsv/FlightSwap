import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class SegmentedTabs extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const SegmentedTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final border = isDark ? AppColors.lineDark : AppColors.deepLight;
    final selectedBg = isDark ? AppColors.primaryDark : AppColors.deepLight;
    final containerBg = isDark ? AppColors.surfaceDark2 : Colors.transparent;

    return Container(
      decoration: BoxDecoration(
        color: containerBg,
        border: Border.all(color: border, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isSel = i == selectedIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSel ? selectedBg : Colors.transparent,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(i == 0 ? 10 : 0),
                    right: Radius.circular(i == tabs.length - 1 ? 10 : 0),
                  ),
                ),
                child: Center(
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      color: isSel
                          ? (isDark ? AppColors.textDark : Colors.white)
                          : (isDark ? AppColors.textDark : AppColors.deepLight),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}