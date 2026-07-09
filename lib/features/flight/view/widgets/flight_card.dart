import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/flight_model.dart';
import 'dart:math';

class FlightCard extends StatefulWidget {
  const FlightCard({
    super.key,
    required this.flight,
    required this.isDark,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.isFavoriteScreen = false,
  });
  final FlightModel flight;
  final bool isDark;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isFavoriteScreen;

  @override
  State<FlightCard> createState() => _FlightCardState();
}

class _FlightCardState extends State<FlightCard> {
  bool _isExpanded = false;

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMine = widget.onEdit != null && !widget.isFavoriteScreen;
    
    // Dark space theme based on the screenshots
    final bgColor = const Color(0xFF020914).withValues(alpha: 0.85); // Very dark, semi-transparent
    final textColor = Colors.white;
    final subtitleColor = Colors.white70;
    final highlightCyan = const Color(0xFF00C4FF); // Bright Cyan
    final highlightOrange = const Color(0xFFFF8A1F); // Orange

    final localeCode = Localizations.localeOf(context).languageCode;
    final depDate = formatFlightDate(widget.flight.departureDate ?? widget.flight.date, localeCode);
    final arrDate = formatFlightDate(widget.flight.arrivalDate ?? widget.flight.date, localeCode);

    // Mock matching percentage for "My swap" grouping simulation
    final int matchingPercentage = isMine ? _getMockMatchingPercentage(widget.flight.effectiveTripId) : 0;
    
    // Border color based on matching percentage (mocked logic)
    Color borderColor = const Color(0xFF2F6FD8).withValues(alpha: 0.6); // Default border
    if (isMine) {
      if (matchingPercentage >= 80) borderColor = const Color(0xFF00FF00); // Green
      else if (matchingPercentage >= 50) borderColor = const Color(0xFFFFD700); // Yellow
      else borderColor = const Color(0xFFFF3B30); // Red
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The Matching Header (only for My Swap, mock implementation for UI)
        if (isMine) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
            child: Row(
              children: [
                Text(
                  'Matching : +$matchingPercentage%',
                  style: TextStyle(
                    color: borderColor,
                    fontWeight: FontWeight.w600,
                    fontSize: AppFonts.s13,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 1,
                    color: borderColor.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ],

        // The actual card
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Card ID / Report Time
                    if (widget.flight.displayReportTime.isNotEmpty) ...[
                      Row(
                        children: [
                          Text(
                            'Report Time: ',
                            style: TextStyle(
                              color: highlightCyan,
                              fontWeight: FontWeight.w500,
                              fontSize: AppFonts.s11,
                            ),
                          ),
                          Text(
                            widget.flight.displayReportTime,
                            style: TextStyle(
                              color: highlightCyan,
                              fontWeight: FontWeight.bold,
                              fontSize: AppFonts.s11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ] else ...[
                       Text(
                        'Card id: ${widget.flight.effectiveTripId}',
                        style: TextStyle(
                          color: highlightCyan,
                          fontWeight: FontWeight.w500,
                          fontSize: AppFonts.s11,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Main Routes / Swap Information
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _AirportBlock(
                            code: widget.flight.departureCode,
                            date: depDate,
                            color: highlightCyan,
                            dateColor: highlightOrange,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Center(
                            child: Text(
                              context.tr('forLabel').toUpperCase(),
                              style: TextStyle(
                                color: highlightOrange,
                                fontWeight: FontWeight.w800,
                                fontSize: AppFonts.s16,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _AirportBlock(
                            code: widget.flight.arrivalCode,
                            date: arrDate,
                            color: highlightCyan,
                            dateColor: highlightOrange,
                          ),
                        ),
                      ],
                    ),

                    // Layover & Leg details
                    if (widget.flight.offerLoList.isNotEmpty || widget.flight.askLoList.isNotEmpty || widget.flight.displayLegs.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.flight.offerLoList.isNotEmpty)
                                  _LoSummary(values: widget.flight.offerLoList, valueColor: subtitleColor),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (widget.flight.displayLegs.isNotEmpty)
                                  RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: subtitleColor,
                                        fontSize: AppFonts.s11,
                                      ),
                                      children: [
                                        const TextSpan(text: 'Day : '),
                                        TextSpan(
                                          text: widget.flight.displayLegs,
                                          style: TextStyle(color: highlightOrange),
                                        ),
                                        const TextSpan(text: ' +'),
                                      ],
                                    ),
                                  ),
                                if (widget.flight.askLoList.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  _LoSummary(values: widget.flight.askLoList, valueColor: subtitleColor),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Expanded Details Section
              if (_isExpanded && widget.flight.details != null && widget.flight.details!.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    widget.flight.details!,
                    style: TextStyle(
                      color: textColor,
                      fontSize: AppFonts.s13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],

              // Bottom Action Row
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Row(
                  children: [
                    // Expand Arrow
                    IconButton(
                      onPressed: _toggleExpand,
                      icon: Icon(
                        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: subtitleColor,
                      ),
                      splashRadius: 24,
                    ),
                    const Spacer(),
                    
                    // Share Button (Outline)
                    _IconButton(
                      icon: Icons.reply,
                      color: Colors.white,
                      flipIcon: true,
                      onTap: () {
                        // Share
                      },
                    ),
                    const SizedBox(width: 8),

                    // Bookmark Button (Outline)
                    _IconButton(
                      icon: widget.isFavoriteScreen ? Icons.bookmark : Icons.bookmark_border,
                      color: widget.isFavoriteScreen ? const Color(0xFF2F6FD8) : Colors.white,
                      onTap: () {
                        // Toggle Favorite
                      },
                    ),
                    const SizedBox(width: 8),

                    // Image Button
                    if (widget.flight.imagePath != null && widget.flight.imagePath!.isNotEmpty)
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.image_outlined, size: 16, color: Colors.white),
                        label: const Text(
                          'Image',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: highlightOrange,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          minimumSize: const Size(60, 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.image_not_supported, size: 16, color: Colors.white),
                        label: const Text(
                          'Image',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade600,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          minimumSize: const Size(60, 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),

                    // Contact or Edit Button
                    ElevatedButton.icon(
                      onPressed: isMine ? widget.onEdit : () {},
                      icon: Icon(isMine ? Icons.edit : Icons.chat_bubble_outline, size: 16, color: Colors.white),
                      label: Text(
                        isMine ? context.tr('edit') : (context.tr('contact') == 'contact' ? 'Contact' : context.tr('contact')),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F6FD8),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                        minimumSize: const Size(60, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _getMockMatchingPercentage(int id) {
    // Generate a pseudo-random matching percentage based on ID for visual consistency
    final random = Random(id);
    return random.nextInt(5) * 20 + 20; // 20, 40, 60, 80, 100
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool flipIcon;

  const _IconButton({required this.icon, required this.color, required this.onTap, this.flipIcon = false});

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = Icon(icon, size: 18, color: color);
    
    if (flipIcon) {
      iconWidget = Transform.scale(
        scaleX: -1,
        child: iconWidget,
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        alignment: Alignment.center,
        child: iconWidget,
      ),
    );
  }
}

class _AirportBlock extends StatelessWidget {
  const _AirportBlock({
    required this.code,
    required this.date,
    required this.color,
    required this.dateColor,
  });
  final String code;
  final String date;
  final Color color;
  final Color dateColor;

  @override
  Widget build(BuildContext context) {
    final bool isSpecial = code == 'OFF' || code == 'MANY' || code == 'RESERVE';
    
    String displayCode = code;
    if (code.toUpperCase() == 'OFF') displayCode = 'Dayoff';
    if (code.toUpperCase() == 'RESERVE') displayCode = 'Reserve';
    if (code.toUpperCase() == 'STANDBY') displayCode = 'Standby';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          displayCode,
          style: TextStyle(
            color: color,
            fontSize: isSpecial ? AppFonts.s22 : AppFonts.s26,
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        if (date.isNotEmpty && date != '--')
          Text(
            date,
            style: TextStyle(
              color: dateColor,
              fontWeight: FontWeight.w800,
              fontSize: AppFonts.s14,
            ),
          ),
      ],
    );
  }
}

class _LoSummary extends StatelessWidget {
  const _LoSummary({required this.values, required this.valueColor});

  final List<String> values;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final text = values.join(', ');
    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: valueColor,
          fontSize: AppFonts.s11,
        ),
        children: [
          const TextSpan(text: 'Layover '),
          TextSpan(
            text: text,
            style: const TextStyle(color: Color(0xFFFF8A1F)),
          ),
        ],
      ),
    );
  }
}

String formatFlightDate(String raw, String localeCode) {
  final normalized = raw.trim();
  final parsed = _tryParseFlightDate(normalized);
  if (parsed == null) {
    return normalized.isNotEmpty ? normalized.toUpperCase() : '--';
  }
  return DateFormat('d.MMM', localeCode).format(parsed);
}

DateTime? _tryParseFlightDate(String raw) {
  if (raw.isEmpty) return null;

  final direct = DateTime.tryParse(raw);
  if (direct != null) return direct;

  const patterns = <String>[
    'd/M/yyyy', 'dd/MM/yyyy', 'd-M-yyyy', 'dd-MM-yyyy',
    'd.M.yyyy', 'dd.MM.yyyy', 'yyyy/M/d', 'yyyy/MM/dd',
    'yyyy-M-d', 'yyyy-MM-dd',
  ];

  for (final pattern in patterns) {
    try {
      return DateFormat(pattern).parseStrict(raw);
    } catch (_) {}
  }
  return null;
}
