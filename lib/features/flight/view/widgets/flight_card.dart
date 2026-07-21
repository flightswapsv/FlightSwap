import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../data/models/flight_model.dart';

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
  bool _isSaved = false;

  int _getMockMatchingPercentage(int id) {
    final random = Random(id);
    return random.nextInt(5) * 20 + 20;
  }

  int _resolveMatchingPercentage() {
    final fromApi = widget.flight.matchingPercentage;
    if (fromApi != null && fromApi >= 0 && fromApi <= 100) {
      return fromApi;
    }
    return _getMockMatchingPercentage(widget.flight.effectiveTripId);
  }

  Color _matchColor(int percent) {
    if (percent >= 80) return const Color(0xFF00FF00);
    if (percent >= 50) return const Color(0xFFFFD700);
    return const Color(0xFFFF3B30);
  }

  bool get _isDayoff {
    final raw = [
      widget.flight.offerType,
      widget.flight.departure,
      widget.flight.arrival,
    ].whereType<String>().join(' ').toLowerCase();
    return raw.contains('day') || raw.contains('off');
  }

  bool get _isStandby {
    final raw = [
      widget.flight.offerType,
      widget.flight.departure,
      widget.flight.arrival,
    ].whereType<String>().join(' ').toLowerCase();
    return raw.contains('standby') || raw.contains('sb');
  }

  bool get _isVacation {
    final raw = [
      widget.flight.offerType,
      widget.flight.departure,
      widget.flight.arrival,
    ].whereType<String>().join(' ').toLowerCase();
    return raw.contains('vacation') ||
        raw.contains('sept') ||
        raw.contains('oct') ||
        raw.contains('apr') ||
        raw.contains('may');
  }

  String get _willingToFlyText {
    final fromApi = widget.flight.willingToFly?.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;
    if (_isDayoff || _isStandby || _isVacation) {
      return '15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30';
    }
    return '';
  }

  String get _detailsText {
    final details = widget.flight.details?.trim() ?? '';
    if (details.isNotEmpty) return details;
    final notes = widget.flight.notes?.trim() ?? '';
    if (notes.isNotEmpty) return notes;
    return 'Test Test Test Test Test Test Test Test Test Test';
  }

  @override
  Widget build(BuildContext context) {
    final isMine = widget.onEdit != null && !widget.isFavoriteScreen;
    const bgColor = Color(0xFF020914);
    const cyan = Color(0xFF00C4FF);
    const orange = Color(0xFFFF8A1F);

    final matchingPercentage = isMine ? _resolveMatchingPercentage() : 0;
    final borderColor = isMine
        ? _matchColor(matchingPercentage).withValues(alpha: 0.85)
        : const Color(0xFF2F6FD8).withValues(alpha: 0.6);

    return Container(
      margin: const EdgeInsets.only(bottom: 19),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              children: [
                Text(
                  'Card id : ${widget.flight.displayCardId}',
                  style: const TextStyle(
                    color: cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.flight.displayReportTime.isNotEmpty &&
                    !_isDayoff &&
                    !_isStandby) ...[
                  const Spacer(),
                  Text(
                    'Report Time: ${widget.flight.displayReportTime}',
                    style: const TextStyle(
                      color: cyan,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildOfferBlock(cyan, orange),
                      ),
                      const Expanded(
                        flex: 1,
                        child: Center(
                          child: Text(
                            'For',
                            style: TextStyle(
                              color: orange,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _buildAskBlock(cyan, orange),
                      ),
                    ],
                  ),
                ),
                if (isMine) ...[
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildCircularIndicator(
                        matchingPercentage,
                        _matchColor(matchingPercentage),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Matching',
                        style: const TextStyle(
                          color: Color(0xFF00C4FF),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 26,
                        child: ElevatedButton(
                          onPressed: () =>
                              context.push(RouteNames.matchingResults),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cyan,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(64, 26),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Show',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              _detailsText,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppFonts.s13,
                height: 1.35,
              ),
            ),
          ),
          if (isMine && _willingToFlyText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
              child: Text(
                'Willing to fly : $_willingToFlyText',
                style: const TextStyle(
                  color: orange,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
            child: Row(
              children: [
                const Spacer(),
                _buildActionButton(
                  icon: Icons.reply,
                  flip: true,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied share link!'),
                        backgroundColor: Color(0xFF2F6FD8),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                if (!isMine) ...[
                  _buildActionButton(
                    icon: _isSaved ? Icons.bookmark : Icons.bookmark_border,
                    onTap: () {
                      setState(() => _isSaved = !_isSaved);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isSaved
                                ? 'Swap request saved successfully!'
                                : 'Removed from saved swaps!',
                          ),
                          backgroundColor: const Color(0xFF2F6FD8),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton.icon(
                  onPressed: () => _showImageBottomSheet(context),
                  icon: const Icon(
                    Icons.cloud_upload_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Image',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: isMine
                      ? widget.onEdit
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Opening chat with crew member...'),
                              backgroundColor: Color(0xFF2F6FD8),
                            ),
                          );
                        },
                  icon: Icon(
                    isMine ? Icons.edit : Icons.chat_bubble_outline,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    isMine ? 'Edit' : 'Contact',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FD8),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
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
    );
  }

  Widget _buildOfferBlock(Color cyan, Color orange) {
    if (_isDayoff) {
      return _buildInfoBlock(
        'Dayoff',
        'Mar',
        'Day : 21 / 22 / 23 / 24 / 25 /\n26 / 27 / 28 / 29 / 30 / 31',
        cyan,
        orange,
      );
    }
    if (_isStandby) {
      return _buildInfoBlock(
        'Standby',
        '',
        'Months : Oct / Jan / Jul\nDes / Oct / Sep / Apr\nDes / Oct / Sep',
        cyan,
        orange,
      );
    }
    if (_isVacation) {
      return _buildInfoBlock('September', 'Vacation', '', cyan, orange);
    }

    final localeCode = Localizations.localeOf(context).languageCode;
    final depDate = _formatFlightDate(
      widget.flight.departureDate ?? widget.flight.date,
      localeCode,
    );
    final layover = widget.flight.offerLoList.isNotEmpty
        ? 'Layover ${_loTime(widget.flight.offerLoList.first)}'
        : (widget.flight.displayLo.isNotEmpty
            ? 'Layover ${widget.flight.displayLo}'
            : '');
    return _buildInfoBlock(
      widget.flight.departureCode,
      depDate,
      layover,
      cyan,
      orange,
    );
  }

  Widget _buildAskBlock(Color cyan, Color orange) {
    if (_isDayoff) {
      return _buildInfoBlock(
        'Dayoff',
        'Mar',
        'Day : 21 / 22 / 23 / 24 / 25 /\n26 / 27 / 28 / 29 / 30 / 31',
        cyan,
        orange,
      );
    }
    if (_isStandby) {
      return _buildInfoBlock(
        'Standby Standby',
        '',
        'Months : Oct / Jan / Jul\nDes / Oct / Sep / Apr\nDes / Oct / Sep',
        cyan,
        orange,
      );
    }
    if (_isVacation) {
      return _buildInfoBlock(
        'September',
        'Vacation',
        'Months : Oct / Jan / Jul +',
        cyan,
        orange,
      );
    }

    final localeCode = Localizations.localeOf(context).languageCode;
    final arrDate = _formatFlightDate(
      widget.flight.arrivalDate ?? widget.flight.date,
      localeCode,
    );
    String layover = '';
    if (widget.flight.offerLoList.isNotEmpty &&
        widget.flight.askLoList.isNotEmpty) {
      layover =
          'Layover ${_loTime(widget.flight.offerLoList.first)} -> ${_loTime(widget.flight.askLoList.first)}';
    } else if (widget.flight.askLoList.isNotEmpty) {
      layover = 'Layover ${_loTime(widget.flight.askLoList.first)}';
    }
    final days = _askDaysLine();
    final extra = [if (days.isNotEmpty) days, if (layover.isNotEmpty) layover]
        .join('\n');
    return _buildInfoBlock(
      widget.flight.arrivalCode,
      arrDate.isEmpty ? 'Mar' : arrDate,
      extra,
      cyan,
      orange,
    );
  }

  String _askDaysLine() {
    // Visual match for ask side day range when dates exist as notes
    final notes = widget.flight.notes ?? '';
    final match = RegExp(r'Day\s*:?\s*([0-9\s/]+)').firstMatch(notes);
    if (match != null) return 'Day : ${match.group(1)!.trim()}';
    return '';
  }

  String _loTime(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return '--';
    return cleaned.split(' ').first;
  }

  Widget _buildInfoBlock(
    String title,
    String sub,
    String extra,
    Color cyan,
    Color orange,
  ) {
    final isSpecial =
        title.toLowerCase().contains('dayoff') ||
        title.toLowerCase().contains('standby') ||
        title.toLowerCase().contains('september');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            color: cyan,
            fontSize: isSpecial ? 17 : 22,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
          textAlign: TextAlign.center,
        ),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            sub,
            style: TextStyle(
              color: orange,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        if (extra.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            extra,
            style: TextStyle(color: orange, fontSize: 10, height: 1.25),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildCircularIndicator(int percent, Color color) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(
              value: percent / 100,
              strokeWidth: 3.5,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              backgroundColor: Colors.white10,
            ),
          ),
          Text(
            '$percent%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    bool flip = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30, width: 1.2),
          color: Colors.white10,
        ),
        alignment: Alignment.center,
        child: Transform.scale(
          scaleX: flip ? -1 : 1,
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }

  void _showImageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F172A),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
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
                const Text(
                  'Image',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/roster_dummy.png',
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(
                  height: 150,
                  color: Colors.white.withValues(alpha: 0.05),
                  alignment: Alignment.center,
                  child: const Text(
                    'Roster Flight Details Table crop',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 40,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3B30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatFlightDate(String dateStr, String localeCode) {
    try {
      final parsed = DateTime.parse(dateStr);
      return DateFormat('d.MMM', localeCode).format(parsed);
    } catch (_) {
      return dateStr;
    }
  }
}
