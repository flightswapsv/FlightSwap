import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.time,
    required this.isMine,
  });

  final String text;
  final String time;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bubbleColor = isMine
        ? (isDark ? const Color(0xFF2F6FD8) : const Color(0xFF3B78E7))
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));
    final textColor = isMine 
        ? Colors.white 
        : (isDark ? Colors.white : Colors.black87);
    final timeColor = isDark
        ? const Color(0xFFA8AFBB)
        : const Color(0xFF808797);

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine)
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: textColor,
                    fontSize: AppFonts.s16,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Text(
            time,
            style: TextStyle(
              color: timeColor,
              fontSize: AppFonts.s12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (isMine) const SizedBox(width: 8),
          if (isMine)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                text,
                style: TextStyle(color: textColor, fontSize: AppFonts.s16),
              ),
            ),
        ],
      ),
    );
  }
}
