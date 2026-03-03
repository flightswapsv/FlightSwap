import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class FlightItemData {
  final String flightNo;
  final String from;
  final String to;
  final String dateLabel;
  final bool showCo;
  final bool isNight;
  final String takeoffTime;
  final String durationLabel;
  final String typeLabel;
  final String details;

  FlightItemData({
    required this.flightNo,
    required this.from,
    required this.to,
    required this.dateLabel,
    required this.showCo,
    required this.isNight,
    required this.takeoffTime,
    required this.durationLabel,
    required this.typeLabel,
    required this.details,
  });
}

class FlightListItem extends StatelessWidget {
  final FlightItemData data;
  final bool expanded;
  final VoidCallback onToggle;
  final bool showDelete;
  final VoidCallback? onDelete;

  const FlightListItem({
    super.key,
    required this.data,
    required this.expanded,
    required this.onToggle,
    this.showDelete = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.surfaceDark : Colors.transparent;
    final line = isDark ? AppColors.lineDark : AppColors.lineLight;
    final text = isDark ? AppColors.textDark : AppColors.lineLight;
    final muted = isDark ? AppColors.textMutedDark : Colors.grey;
    final primary = isDark ? AppColors.textDark : AppColors.deepLight;

    final borderRadius = BorderRadius.circular(10);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: borderRadius,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: borderRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Text(data.flightNo, style: TextStyle(color: text, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 10),
                  Text("${data.from} → ${data.to}", style: TextStyle(color: text, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 10),
                  Text(data.dateLabel, style: TextStyle(color: text, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  if (data.showCo)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text("CO", style: TextStyle(color: text, fontWeight: FontWeight.w800)),
                    ),
                  Icon(data.isNight ? Icons.nightlight_round : Icons.wb_sunny,
                      color: data.isNight ? muted : Colors.amber),
                  const SizedBox(width: 6),
                  Icon(expanded ? Icons.expand_less : Icons.expand_more, color: text),
                ],
              ),
            ),
          ),

          Divider(height: 1, color: line),

          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flight_takeoff, size: 18, color: muted),
                      const SizedBox(width: 6),
                      Text(data.takeoffTime, style: TextStyle(color: muted, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 14),
                      Icon(Icons.access_time, size: 18, color: muted),
                      const SizedBox(width: 6),
                      Text("Re : ${data.durationLabel}", style: TextStyle(color: muted, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 14),
                      Text(data.typeLabel, style: TextStyle(color: primary, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text("Details :", style: TextStyle(color: primary, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(data.details, style: TextStyle(color: muted)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _chipBox(context, Icon(Icons.access_time, size: 18, color: text)),
                      const SizedBox(width: 8),
                      _chipBox(context, Text("3", style: TextStyle(color: text, fontWeight: FontWeight.w900))),
                      const SizedBox(width: 8),
                      _chipBox(context, Icon(Icons.chat_bubble_outline, size: 18, color: text)),
                      const Spacer(),
                      if (showDelete)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          onPressed: onDelete,
                          child: const Text("Delete"),
                        ),
                      const SizedBox(width: 8),
                      Icon(Icons.expand_less, color: text),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _chipBox(BuildContext context, Widget child) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.lineDark : AppColors.lineLight;

    return Container(
      width: 38,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}