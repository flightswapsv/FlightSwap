import 'package:flutter/material.dart';

class FlightItemData {
  final String flightNo;
  final String from;
  final String to;
  final String dateLabel;
  final bool showCo;
  final bool isNight;
  final String takeoffTime;
  final String durationLabel;
  final String typeLabel; // International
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
    const blue = Color(0xFF1B2A41);
    const line = Color(0xFF2B4EA1);

    Widget header() {
      return InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Text(data.flightNo, style: const TextStyle(color: line, fontWeight: FontWeight.w700)),
              const SizedBox(width: 10),
              Text("${data.from} → ${data.to}", style: const TextStyle(color: line, fontWeight: FontWeight.w700)),
              const SizedBox(width: 10),
              Text(data.dateLabel, style: const TextStyle(color: line, fontWeight: FontWeight.w700)),
              const Spacer(),
              if (data.showCo)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Text("CO", style: TextStyle(color: line, fontWeight: FontWeight.w700)),
                ),
              Icon(data.isNight ? Icons.nightlight_round : Icons.wb_sunny, color: data.isNight ? Colors.grey : Colors.amber),
              const SizedBox(width: 6),
              Icon(expanded ? Icons.expand_less : Icons.expand_more, color: line),
            ],
          ),
        ),
      );
    }

    Widget expandedBody() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.flight_takeoff, size: 18, color: Colors.grey),
              const SizedBox(width: 6),
              Text(data.takeoffTime, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
              const SizedBox(width: 14),
              const Icon(Icons.access_time, size: 18, color: Colors.grey),
              const SizedBox(width: 6),
              Text("Re : ${data.durationLabel}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
              const SizedBox(width: 14),
              Text(data.typeLabel, style: const TextStyle(color: blue, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          const Text("Details :", style: TextStyle(color: blue, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            data.details,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _iconChip(Icons.access_time, " "),
              const SizedBox(width: 8),
              _chipText("3"),
              const SizedBox(width: 8),
              _iconChip(Icons.chat_bubble_outline, " "),
              const SizedBox(width: 8),
              _iconChip(Icons.check_circle_outline, " "),
              const Spacer(),
              if (showDelete)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: onDelete,
                  child: const Text("Delete"),
                ),
              const SizedBox(width: 8),
              const Icon(Icons.expand_less, color: line),
            ],
          ),
          const SizedBox(height: 8),
        ],
      );
    }

    return Column(
      children: [
        header(),
        const Divider(height: 1, color: line),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: expandedBody(),
          ),
        ),
      ],
    );
  }

  static Widget _iconChip(IconData icon, String text) {
    const line = Color(0xFF2B4EA1);
    return Container(
      width: 36,
      height: 34,
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: line, size: 18),
    );
  }

  static Widget _chipText(String text) {
    const line = Color(0xFF2B4EA1);
    return Container(
      width: 36,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
    );
  }
}