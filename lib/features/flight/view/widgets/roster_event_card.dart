import 'package:flutter/material.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/roster_models.dart';

class RosterEventCard extends StatelessWidget {
  final RosterEvent event;

  const RosterEventCard({super.key, required this.event});

  Color _getPrimaryColor() {
    switch (event.type) {
      case RosterEventType.flight:
        return event.isDhd ? const Color(0xFFFFC107) : Colors.white;
      case RosterEventType.report:
      case RosterEventType.release:
        return AppColors.swapAccent;
      case RosterEventType.layover:
        return Colors.white;
      case RosterEventType.dayoff:
        return const Color(0xFFFFEB3B);
      case RosterEventType.holiday:
        return const Color(0xFFCE93D8);
      case RosterEventType.reserve:
        return const Color(0xFF81C784);
      case RosterEventType.foa:
        return const Color(0xFF4FC3F7);
    }
  }

  IconData? _getIcon() {
    switch (event.type) {
      case RosterEventType.flight:
        return null;
      case RosterEventType.report:
        return Icons.login_rounded;
      case RosterEventType.release:
        return Icons.logout_rounded;
      case RosterEventType.layover:
        return Icons.hotel_outlined;
      case RosterEventType.dayoff:
        return Icons.sentiment_satisfied_alt;
      case RosterEventType.holiday:
        return Icons.event_available_outlined;
      case RosterEventType.reserve:
        return Icons.access_time;
      case RosterEventType.foa:
        return Icons.calendar_today_outlined;
    }
  }

  String _getTitle() {
    switch (event.type) {
      case RosterEventType.flight:
        if (event.isDhd) return '${event.flightNumber} / DHD';
        return event.flightNumber ?? '';
      case RosterEventType.report:
        return 'Report';
      case RosterEventType.release:
        return 'Release';
      case RosterEventType.layover:
        return 'Layover';
      case RosterEventType.dayoff:
        return 'Dayoff';
      case RosterEventType.holiday:
        return 'Holiday';
      case RosterEventType.reserve:
        return 'Reserve';
      case RosterEventType.foa:
        return 'FOA';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getPrimaryColor();
    final icon = _getIcon();
    final title = _getTitle();

    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: color, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: color, size: 20),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: AppFonts.s16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.calendar_month_outlined, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    event.date,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: AppFonts.s14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: _buildDetailsRow()),
              const SizedBox(width: 8),
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primaryTab,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Row(
                  children: const [
                    Icon(Icons.edit_outlined, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Edit',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: AppFonts.s14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDetailsRow() {
    if (event.type == RosterEventType.flight) {
      return Row(
        children: [
          Text(
            '${event.departureAirport} ${event.departureTime}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.flight_takeoff, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Text(
            '${event.arrivalAirport} ${event.arrivalTime}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    } else {
      return Row(
        children: [
          if (event.location != null) ...[
            Text(
              'Location : ${event.location}',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 12),
          ],
          if (event.reportTime != null)
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14),
                children: [
                  const TextSpan(text: 'Report Time: ', style: TextStyle(color: Color(0xFF607D8B))),
                  TextSpan(text: event.reportTime, style: const TextStyle(color: AppColors.primaryTab, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          if (event.fromTime != null && event.toTime != null)
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 14),
                  children: [
                    const TextSpan(text: 'From: ', style: TextStyle(color: Color(0xFF607D8B))),
                    TextSpan(text: event.fromTime, style: const TextStyle(color: AppColors.primaryTab, fontWeight: FontWeight.w700)),
                    const TextSpan(text: '  -  To: ', style: TextStyle(color: Color(0xFF607D8B))),
                    TextSpan(text: event.toTime, style: const TextStyle(color: AppColors.primaryTab, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
        ],
      );
    }
  }
}
