import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/publish_trip_request.dart';
import '../../data/models/roster_models.dart';
import 'roster_summary_dialog.dart';
import 'roster_details_bottom_sheet.dart';
import 'roster_alert_dialog.dart';
import 'roster_new_swap_view.dart';

class RosterCalendarView extends StatefulWidget {
  const RosterCalendarView({super.key, this.onPublishTrip});

  final ValueChanged<PublishTripRequest>? onPublishTrip;

  @override
  State<RosterCalendarView> createState() => _RosterCalendarViewState();
}

class _RosterCalendarViewState extends State<RosterCalendarView> {
  bool _showNewSwap = false;

  @override
  Widget build(BuildContext context) {
    if (_showNewSwap) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: RosterNewSwapView(
          onCancel: () => setState(() => _showNewSwap = false),
          onSubmit: (request) {
            widget.onPublishTrip?.call(request);
            setState(() => _showNewSwap = false);
          },
        ),
      );
    }

    final now = DateTime.now();
    final monthsToDisplay = List.generate(3, (index) {
      return DateTime(now.year, now.month + index, 1);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _pillButton(
              icon: Icons.keyboard_arrow_down,
              label: 'Alert',
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const RosterAlertBottomSheet(),
                );
              },
            ),
            _pillButton(
              icon: Icons.add,
              label: 'Upload roster',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Upload roster'),
                    backgroundColor: AppColors.primaryTab,
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: _pillButton(
            icon: Icons.add,
            label: 'New swap',
            onTap: () => setState(() => _showNewSwap = true),
          ),
        ),
        const SizedBox(height: 32),
        ...monthsToDisplay.expand((monthDate) {
          return [
            Container(
              padding: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                DateFormat('MMM , yyyy').format(monthDate),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                  .map(
                    (day) => Container(
                      width: 42,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        day,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            _buildCalendarGrid(context, monthDate),
            const SizedBox(height: 32),
          ];
        }),
      ],
    );
  }

  Widget _pillButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primaryTab, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primaryTab,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(BuildContext context, DateTime monthDate) {
    final startWeekday = DateTime(monthDate.year, monthDate.month, 1).weekday;
    final startColumn = startWeekday == 7 ? 0 : startWeekday;
    final totalDays = DateUtils.getDaysInMonth(monthDate.year, monthDate.month);
    final totalCells = (startColumn + totalDays > 35) ? 42 : 35;

    final days = List.generate(totalCells, (i) {
      final dayNumber = i - startColumn + 1;
      if (dayNumber < 1 || dayNumber > totalDays) return null;
      return dayNumber;
    });

    final rows = <Widget>[];
    final rowCount = totalCells ~/ 7;
    for (var i = 0; i < rowCount; i++) {
      final rowDays = days.sublist(i * 7, (i + 1) * 7);
      rows.add(
        Padding(
          // 2–3px visual gap between calendar rows / duty blocks
          padding: const EdgeInsets.only(bottom: 3),
          child: Row(
            children: List.generate(7, (colIndex) {
              final day = rowDays[colIndex];
              return Expanded(
                child: Padding(
                  // 2–3px gap between day squares
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: _buildDayCell(context, day, colIndex, monthDate),
                ),
              );
            }),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  /// Duty ranges stay visually continuous via shared fill + borders.
  (bool isDuty, bool isStart, bool isEnd) _dutyMeta(int day) {
    if (day == 9 || day == 10) {
      return (true, day == 9, day == 10);
    }
    if (day >= 22 && day <= 25) {
      return (true, day == 22, day == 25);
    }
    if (day == 31) {
      return (true, true, true);
    }
    return (false, false, false);
  }

  Widget _buildDayCell(
    BuildContext context,
    int? day,
    int colIndex,
    DateTime monthDate,
  ) {
    if (day == null) {
      return const SizedBox(height: 68);
    }

    final duty = _dutyMeta(day);
    final isDutyBlock = duty.$1;
    final isStartOfBlock = duty.$2;
    final isEndOfBlock = duty.$3;

    // Day 21 = selected pill only (design), not a filled duty block.
    final isSelectedPill = day == 21;
    final hasIcon =
        day == 4 || day == 7 || day == 15 || day == 17 || day == 18 || day == 20;

    final borderColor =
        isDutyBlock ? AppColors.primaryTab : Colors.transparent;
    final bgColor = isDutyBlock
        ? AppColors.primaryTab.withValues(alpha: 0.15)
        : null;

    return GestureDetector(
      onTap: () => _handleDayTap(context, day, monthDate),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            top: BorderSide(color: borderColor, width: 1.5),
            bottom: BorderSide(color: borderColor, width: 1.5),
            left: BorderSide(
              color: isStartOfBlock ? borderColor : Colors.transparent,
              width: 1.5,
            ),
            right: BorderSide(
              color: isEndOfBlock ? borderColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          borderRadius: BorderRadius.horizontal(
            left: isStartOfBlock ? const Radius.circular(8) : Radius.zero,
            right: isEndOfBlock ? const Radius.circular(8) : Radius.zero,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: isSelectedPill
                  ? BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    )
                  : null,
              child: Text(
                '$day',
                style: TextStyle(
                  color: isSelectedPill ? Colors.black : Colors.white,
                  fontWeight:
                      isSelectedPill ? FontWeight.w800 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (hasIcon)
              _buildDayIcon(day)
            else ...[
              const Text(
                'JED',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 2),
              Container(width: 28, height: 1.5, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayIcon(int day) {
    if (day == 7 || day == 15 || day == 20) {
      return const Icon(
        Icons.sentiment_satisfied_alt,
        color: Color(0xFFFFD54F),
        size: 14,
      );
    }
    if (day == 4) {
      return const Icon(Icons.calendar_month, color: Color(0xFF4FC3F7), size: 14);
    }
    if (day == 17) {
      return const Icon(Icons.event_available, color: Color(0xFFCE93D8), size: 14);
    }
    if (day == 18) {
      return const Icon(Icons.access_time, color: Color(0xFF81C784), size: 14);
    }
    return const SizedBox.shrink();
  }

  void _handleDayTap(BuildContext context, int day, DateTime monthDate) {
    final dateTitle =
        DateFormat('EEE d, MMM').format(DateTime(monthDate.year, monthDate.month, day));

    if (day == 1) {
      showRosterSummaryDialog(
        context,
        dateTitle: dateTitle,
        events: const [
          RosterEvent(
            type: RosterEventType.flight,
            date: '',
            departureAirport: 'JED',
            arrivalAirport: 'RUH',
          ),
          RosterEvent(
            type: RosterEventType.flight,
            date: '',
            departureAirport: 'RUH',
            arrivalAirport: 'JED',
          ),
        ],
        onAllDetails: () {
          Navigator.pop(context);
          showRosterDetailsBottomSheet(
            context,
            dateTitle: dateTitle,
            events: _sampleTimeline(),
          );
        },
      );
    } else if (day == 4) {
      showRosterSummaryDialog(
        context,
        dateTitle: dateTitle,
        events: const [
          RosterEvent(
            type: RosterEventType.foa,
            date: '',
            location: 'FRA',
            fromTime: '15:45',
            toTime: '14:45',
          ),
        ],
      );
    } else if (day == 7 || day == 15 || day == 20) {
      showRosterSummaryDialog(
        context,
        dateTitle: dateTitle,
        events: const [
          RosterEvent(
            type: RosterEventType.dayoff,
            date: '',
            location: 'FRA',
            fromTime: '15:45',
            toTime: '14:45',
          ),
        ],
      );
    } else if (day == 9 || day == 10) {
      showRosterSummaryDialog(
        context,
        dateTitle: dateTitle,
        events: const [
          RosterEvent(
            type: RosterEventType.flight,
            date: '',
            departureAirport: 'JED',
            arrivalAirport: 'FRA',
          ),
          RosterEvent(
            type: RosterEventType.flight,
            date: '',
            departureAirport: 'JED',
            arrivalAirport: 'FRA',
          ),
        ],
        onAllDetails: () {
          Navigator.pop(context);
          showRosterDetailsBottomSheet(
            context,
            dateTitle:
                '${DateFormat('EEE d, MMM').format(DateTime(monthDate.year, monthDate.month, 9))} -> ${DateFormat('EEE d, MMM').format(DateTime(monthDate.year, monthDate.month, 10))}',
            events: _sampleTimeline(),
          );
        },
      );
    } else if (day == 17) {
      showRosterSummaryDialog(
        context,
        dateTitle: dateTitle,
        events: const [
          RosterEvent(
            type: RosterEventType.holiday,
            date: '',
            location: 'FRA',
            fromTime: '15:45',
            toTime: '14:45',
          ),
        ],
      );
    } else if (day == 18) {
      showRosterSummaryDialog(
        context,
        dateTitle: dateTitle,
        events: const [
          RosterEvent(
            type: RosterEventType.reserve,
            date: '',
            location: 'FRA',
            fromTime: '15:45',
            toTime: '14:45',
          ),
        ],
      );
    }
  }

  List<RosterEvent> _sampleTimeline() => const [
        RosterEvent(
          type: RosterEventType.report,
          date: '',
          location: 'JED',
          reportTime: '19:50',
        ),
        RosterEvent(
          type: RosterEventType.flight,
          date: '',
          flightNumber: 'SV2231',
          departureAirport: 'JED',
          departureTime: '09:45',
          arrivalAirport: 'FRA',
          arrivalTime: '14:45',
        ),
        RosterEvent(
          type: RosterEventType.flight,
          date: '',
          flightNumber: 'SV2231',
          departureAirport: 'JED',
          departureTime: '09:45',
          arrivalAirport: 'FRA',
          arrivalTime: '14:45',
        ),
        RosterEvent(
          type: RosterEventType.layover,
          date: '',
          location: 'FRA',
          fromTime: '15:45',
          toTime: '14:45',
        ),
        RosterEvent(
          type: RosterEventType.flight,
          date: '',
          flightNumber: 'SV2231',
          isDhd: true,
          departureAirport: 'JED',
          departureTime: '09:45',
          arrivalAirport: 'FRA',
          arrivalTime: '14:45',
        ),
        RosterEvent(
          type: RosterEventType.release,
          date: '',
          location: 'FRA',
          fromTime: '15:45',
          toTime: '14:45',
        ),
      ];
}
