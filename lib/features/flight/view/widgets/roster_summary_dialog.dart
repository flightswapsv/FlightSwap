import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/roster_models.dart';
import 'roster_event_card.dart';

class RosterSummaryDialog extends StatelessWidget {
  final String dateTitle;
  final List<RosterEvent> events;
  final VoidCallback? onAllDetails;

  const RosterSummaryDialog({
    super.key,
    required this.dateTitle,
    required this.events,
    this.onAllDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1), width: 1.2),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (onAllDetails != null) ...[
            for (var i = 0; i < events.length; i++) ...[
              if (i > 0) const SizedBox(height: 3),
              _FlightRouteBox(event: events[i]),
            ],
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: onAllDetails,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryTab,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: const Text(
                  'All details',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ] else ...[
            for (var i = 0; i < events.length; i++) ...[
              if (i > 0) const SizedBox(height: 3),
              RosterEventCard(event: events[i]),
            ],
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3B30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlightRouteBox extends StatelessWidget {
  const _FlightRouteBox({required this.event});
  final RosterEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.2),
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFF0F172A).withValues(alpha: 0.4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            event.departureAirport ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Icon(Icons.flight, color: Colors.white, size: 18),
          ),
          Text(
            event.arrivalAirport ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showRosterSummaryDialog(
  BuildContext context, {
  required String dateTitle,
  required List<RosterEvent> events,
  VoidCallback? onAllDetails,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => RosterSummaryDialog(
      dateTitle: dateTitle,
      events: events,
      onAllDetails: onAllDetails,
    ),
  );
}
