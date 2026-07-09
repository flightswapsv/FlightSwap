import 'package:flutter/material.dart';

class RosterCalendarView extends StatelessWidget {
  const RosterCalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        // Top Action Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Alert Button
            Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Row(
                children: [
                  const Icon(Icons.keyboard_arrow_down, color: Color(0xFF2F6FD8), size: 20),
                  const SizedBox(width: 4),
                  const Text(
                    'Alert',
                    style: TextStyle(
                      color: Color(0xFF2F6FD8),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            // Upload roster Button
            Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Color(0xFF2F6FD8), size: 18),
                  const SizedBox(width: 6),
                  const Text(
                    'Upload roster',
                    style: TextStyle(
                      color: Color(0xFF2F6FD8),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // New Swap Button
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, color: Color(0xFF2F6FD8), size: 18),
                const SizedBox(width: 6),
                const Text(
                  'New swap',
                  style: TextStyle(
                    color: Color(0xFF2F6FD8),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Month Header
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
          child: const Text(
            'Jan , 2026',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Day Headers (Sun, Mon, etc.)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) {
            return Container(
              width: 42,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2), // Pill background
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
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Mock Calendar Grid
        // To handle the complex borders accurately, we'll build a grid of rows.
        _buildCalendarGrid(),
        
        const SizedBox(height: 24),
        
        // Next Month Header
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
          child: const Text(
            'Mar , 2026',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Next Month Day Headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) {
            return Container(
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
            );
          }).toList(),
        ),
        const SizedBox(height: 40), // Spacing for bottom nav
      ],
    );
  }

  Widget _buildCalendarGrid() {
    // We mock the dates based on the Figma for Jan 2026
    // The days start on Sunday (day 1 is Sun)
    final days = List.generate(35, (i) {
      if (i < 0 || i > 30) return null; // Only Jan 1 to 31
      return i + 1;
    });

    final rows = <Widget>[];
    for (int i = 0; i < 5; i++) {
      final rowDays = days.sublist(i * 7, (i + 1) * 7);
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (colIndex) {
              final day = rowDays[colIndex];
              return _buildDayCell(day, colIndex);
            }),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildDayCell(int? day, int colIndex) {
    if (day == null) {
      return const SizedBox(width: 46, height: 60); // Empty cell
    }

    // Determine specific styling based on Figma mockup for Jan 2026
    bool isDutyBlock = false;
    bool isStartOfBlock = false;
    bool isEndOfBlock = false;
    bool isCurrentDay = false; // Day 21 in Figma has white bg for date

    // Blocks:
    // Block 1: Day 9-10 (Mon-Tue)
    if (day == 9 || day == 10) {
      isDutyBlock = true;
      if (day == 9) isStartOfBlock = true;
      if (day == 10) isEndOfBlock = true;
    }
    // Block 2: Day 22-25 (Sun-Wed)
    if (day >= 22 && day <= 25) {
      isDutyBlock = true;
      if (day == 22) isStartOfBlock = true;
      if (day == 25) isEndOfBlock = true;
    }
    // Block 3: Day 31 (Tue)
    if (day == 31) {
      isDutyBlock = true;
      isStartOfBlock = true;
      isEndOfBlock = true;
    }

    if (day == 21) {
      isCurrentDay = true;
    }

    // Determine if it needs a blue outline instead of duty block fill
    bool hasBlueOutline = isDutyBlock || isCurrentDay;
    Color? bgColor = isDutyBlock ? const Color(0xFF2F6FD8).withValues(alpha: 0.15) : null;
    Color borderColor = hasBlueOutline ? const Color(0xFF2F6FD8) : Colors.transparent;

    // Build the container with complex borders
    return Container(
      width: 46,
      height: 70, // Increased height to fit airport code and icons
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: borderColor, width: 1.5),
          bottom: BorderSide(color: borderColor, width: 1.5),
          left: BorderSide(
            color: (isStartOfBlock || isCurrentDay || colIndex == 0) ? borderColor : Colors.transparent,
            width: 1.5,
          ),
          right: BorderSide(
            color: (isEndOfBlock || isCurrentDay || colIndex == 6) ? borderColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        borderRadius: BorderRadius.horizontal(
          left: (isStartOfBlock || isCurrentDay || colIndex == 0) ? const Radius.circular(8) : Radius.zero,
          right: (isEndOfBlock || isCurrentDay || colIndex == 6) ? const Radius.circular(8) : Radius.zero,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          // Date number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: isCurrentDay
                ? BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  )
                : null,
            child: Text(
              '$day',
              style: TextStyle(
                color: isCurrentDay ? Colors.black : Colors.white,
                fontWeight: isCurrentDay ? FontWeight.w800 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 2),
          // Airport code
          const Text(
            'JED',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          // Underline
          Container(
            width: 32,
            height: 1.5,
            color: Colors.white,
          ),
          // Icon space (if applicable)
          const SizedBox(height: 4),
          _buildDayIcon(day),
        ],
      ),
    );
  }

  Widget _buildDayIcon(int day) {
    if (day == 7 || day == 15 || day == 20) {
      return const Icon(Icons.sentiment_satisfied_alt, color: Color(0xFFFFD54F), size: 14);
    } else if (day == 4) {
      return const Icon(Icons.calendar_month, color: Color(0xFF4FC3F7), size: 14);
    } else if (day == 17) {
      return const Icon(Icons.event_available, color: Color(0xFFCE93D8), size: 14);
    } else if (day == 18) {
      return const Icon(Icons.access_time, color: Color(0xFF81C784), size: 14);
    }
    return const SizedBox(height: 14); // Placeholder for alignment
  }
}
