import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/flight_model.dart';

class FlightCard extends StatelessWidget {
  const FlightCard({
    super.key,
    required this.flight,
    required this.isDark,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });
  final FlightModel flight;
  final bool isDark;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? const Color(0xFF00C4FF) : AppColors.primary;
    final flightNumberColor = const Color(0xFF8A8F9E);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF8A8F9E);
    final localeCode = Localizations.localeOf(context).languageCode;

    final depDate = formatFlightDate(flight.departureDate ?? flight.date, localeCode);
    final arrDate = formatFlightDate(flight.arrivalDate ?? flight.date, localeCode);

    final child = Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF040404) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      flight.flightNumber.isEmpty ? '--' : flight.flightNumber,
                      style: TextStyle(
                        color: flightNumberColor,
                        fontWeight: FontWeight.w800,
                        fontSize: AppFonts.s16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (flight.displayReportTime.isNotEmpty) ...[
                      Text(
                        context.tr('reportTimeLabel'),
                        style: TextStyle(color: mutedColor, fontSize: AppFonts.s12),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        flight.displayReportTime,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: AppFonts.s12,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (flight.displayLegs.isNotEmpty) ...[
                      _Badge(label: flight.displayLegs),
                      const SizedBox(width: 6),
                    ],
                    if (flight.displayFlyType.isNotEmpty)
                      _Badge(label: flight.displayFlyType),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _AirportBlock(code: flight.departureCode, date: depDate, isDark: isDark),
                    Text(
                      context.tr('forLabel'),
                      style: const TextStyle(
                        color: Color(0xFFFF8A1F),
                        fontWeight: FontWeight.w800,
                        fontSize: AppFonts.s18,
                      ),
                    ),
                    _AirportBlock(code: flight.arrivalCode, date: arrDate, isDark: isDark),
                  ],
                ),
                if (flight.offerLoList.isNotEmpty || flight.askLoList.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: _LoSummary(
                            values: flight.offerLoList.isNotEmpty
                                ? flight.offerLoList
                                : [context.tr('none')],
                            valueColor: const Color(0xFFFACC15),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _LoSummary(
                            values: flight.arrivalCode == 'OFF'
                                ? [context.tr('none')]
                                : flight.askLoList.isNotEmpty
                                    ? flight.askLoList
                                    : [context.tr('none')],
                            valueColor: flight.arrivalCode == 'OFF'
                                ? const Color(0xFFFF8A1F)
                                : Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (onEdit != null || onDelete != null) ...[
                  const Divider(color: AppColors.primary, thickness: 1.0, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onEdit != null) ...[
                        TextButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(context.tr('edit')),
                          style: TextButton.styleFrom(
                            foregroundColor: textColor,
                            textStyle: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (onDelete != null) ...[
                        TextButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                          label: Text(
                            context.tr('delete'),
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            textStyle: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}

String formatFlightDate(String raw, String localeCode) {
  final normalized = raw.trim();
  final parsed = _tryParseFlightDate(normalized);
  if (parsed == null) {
    return normalized.isNotEmpty ? normalized.toUpperCase() : '--';
  }
  return DateFormat('d.MMM', localeCode).format(parsed).toUpperCase();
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

class _AirportBlock extends StatelessWidget {
  const _AirportBlock({required this.code, required this.date, required this.isDark});
  final String code;
  final String date;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? const Color(0xFF00C4FF) : AppColors.primary;
    const offColor = Color(0xFFFF8A1F);
    return Row(
      children: [
        Text(
          code,
          style: TextStyle(
            color: code == 'OFF' ? offColor : color,
            fontSize: AppFonts.s24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Text(date, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF3B2D00),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFACC15)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFFACC15),
          fontSize: AppFonts.s11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LoSummary extends StatelessWidget {
  const _LoSummary({required this.values, required this.valueColor});

  final List<String> values;
  final Color valueColor;

  static const _domColor = Color(0xFFFACC15);
  static const _interColor = Colors.redAccent;
  static const _noneColor = Color(0xFFFF8A1F);

  Color _colorForChunk(String chunk) {
    final lower = chunk.toLowerCase();
    if (lower == 'none' || chunk == 'لا يوجد') return _noneColor;
    if (lower.contains('inter') || lower.contains('دولي')) return _interColor;
    if (lower.contains('dom') || lower.contains('محلي')) return _domColor;
    return valueColor;
  }

  String _displayText(String chunk) {
    var s = chunk.trim();
    final lower = s.toLowerCase();
    for (final kw in const ['dom', 'inter', 'محلي', 'دولي']) {
      final idx = kw == 'محلي' || kw == 'دولي' ? s.indexOf(kw) : lower.indexOf(kw);
      if (idx == -1) continue;
      final tail = s.substring(idx + kw.length).trim();
      if (tail.isEmpty) {
        s = s.substring(0, idx).trim();
        break;
      }
    }
    return s;
  }

  Widget _buildChunk(String chunk) {
    final trimmed = chunk.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();
    final display = _displayText(trimmed);
    if (display.isEmpty) return const SizedBox.shrink();
    return Text(
      display,
      style: TextStyle(
        color: _colorForChunk(trimmed),
        fontSize: AppFonts.s12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildValue(String value) {
    final chunks = value.split(',');
    if (chunks.length > 1) {
      return Wrap(spacing: 6, runSpacing: 2, children: chunks.map(_buildChunk).toList());
    }
    return _buildChunk(value);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        Text(
          context.tr('lo'),
          style: const TextStyle(
            color: Color(0xFF2F6FD8),
            fontSize: AppFonts.s12,
            fontWeight: FontWeight.w500,
          ),
        ),
        ...values.map(_buildValue),
      ],
    );
  }
}
