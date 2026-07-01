import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';

// ─── Shared popup overlay helpers ────────────────────────────────────────────

Color flightPopupScrimColor(bool isDark) {
  return isDark
      ? Colors.black.withValues(alpha: 0.34)
      : Colors.white.withValues(alpha: 0.62);
}

ImageFilter flightPopupBlur() => ImageFilter.blur(sigmaX: 100, sigmaY: 100);

class FlightPopupOverlay extends StatelessWidget {
  const FlightPopupOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: null, // تعطيل الإغلاق عند الضغط على الخلفية
            child: BackdropFilter(
              filter: flightPopupBlur(),
              child: Container(color: flightPopupScrimColor(isDark)),
            ),
          ),
          Center(child: child),
        ],
      ),
    );
  }
}

// ─── Airport options builders ─────────────────────────────────────────────────

List<String> buildOfferAirportOptions(List<String> base) {
  const fixed = ['JED', 'RUH', 'RT', 'RR', 'OFF', 'ANY'];
  final remaining = base.where((a) => !fixed.contains(a)).toList();
  return [...fixed, ...remaining];
}

List<String> buildAskAirportOptions(List<String> base) {
  const fixed = ['OFF', 'RT', 'RR', 'JED', 'RUH', 'ANY'];
  final remaining = base.where((a) => !fixed.contains(a)).toList();
  return [...fixed, ...remaining];
}

// ─── Public dialog functions ──────────────────────────────────────────────────

Future<String?> showFlyTypeDialog(
  BuildContext context, {
  String initial = '',
}) async {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => _FlyTypePickerDialog(initial: initial),
  );
}

Future<String?> showLegsDialog(
  BuildContext context, {
  String initial = '',
}) async {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (context) {
      final controller = TextEditingController(
        text: initial.replaceAll(RegExp(r'[^0-9]'), ''),
      );
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

      return FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          // تقليل المسافة الرأسية قليلاً عند فتح الكيبورد لرفعه دون ضغطه
          insetPadding: EdgeInsets.symmetric(horizontal: 18, vertical: keyboardOpen ? 120 : 220),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x10000000) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: isDark ? Colors.white : AppColors.primary, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.transparent
                        : const Color.fromARGB(255, 202, 211, 225),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white : const Color(0xFFCAD3E1),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: 1,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.primary,
                      fontSize: AppFonts.s16,
                    ),
                    decoration: InputDecoration(
                      hintText: context.tr('legs'),
                      hintStyle: TextStyle(
                        color: isDark ? const Color(0xFFB9C1D4) : const Color(0xFF7F8897),
                        fontSize: AppFonts.s16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onSubmitted: (_) => Navigator.pop(context, controller.text.trim()),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, controller.text.trim()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('apply'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<String?> showAirportDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  String initial = '',
  Alignment alignment = const Alignment(0, -0.08),
}) async {
  final initialAirport = _resolveInitialAirportOption(options, initial);

  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => _AirportPickerDialog(
      title: title,
      options: options,
      initialAirport: initialAirport,
      alignment: alignment,
    ),
  );
}

Future<String?> showTimeDialog(
  BuildContext context, {
  String initial = '',
}) async {
  final parts = initial.split(':');
  final initialHour = _parseTimePart(
    parts.isEmpty ? '' : parts.first,
    max: 23,
    fallback: 19,
  );
  final initialMinute = _parseTimePart(
    parts.length < 2 ? '' : parts[1],
    max: 59,
    fallback: 0,
  );

  final result = await showDialog<_ReportTimeValue>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => _ReportTimePickerDialog(
      initialHour: initialHour,
      initialMinute: initialMinute,
    ),
  );

  if (result == null) return null;
  final hh = result.hour.toString().padLeft(2, '0');
  final mm = result.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

Future<String?> showFlightDateDialog(
  BuildContext context, {
  String initial = '',
}) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final parsedInitial = DateTime.tryParse(initial);
  final firstDate = today;
  final lastDate = DateTime(now.year + 2, 12, 31);

  final initialDate =
      parsedInitial != null &&
          !parsedInitial.isBefore(firstDate) &&
          !parsedInitial.isAfter(lastDate)
      ? parsedInitial
      : now;

  final picked = await showDialog<DateTime>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => _FlightDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    ),
  );

  if (picked == null) return null;
  return DateFormat('yyyy-MM-dd').format(picked);
}

Future<String?> showDetailsDialog(
  BuildContext context, {
  required String initial,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (context) {
      final controller = TextEditingController(text: initial);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
      final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

      return FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 18, vertical: keyboardOpen ? 100 : 180),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x10000000) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: primaryOrWhite, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 84,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.transparent
                        : const Color.fromARGB(255, 202, 211, 225),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white : const Color(0xFFCAD3E1),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: null,
                    expands: true,
                    style: TextStyle(color: primaryOrWhite, fontSize: AppFonts.s16),
                    decoration: InputDecoration(
                      hintText: '${context.tr('details')} :',
                      hintStyle: TextStyle(
                        color: isDark ? const Color(0xFFB9C1D4) : const Color(0xFF7F8897),
                        fontSize: AppFonts.s16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, controller.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('apply'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<String?> showFlightNumberDialog(
  BuildContext context, {
  required String initial,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (context) {
      final controller = TextEditingController(text: initial);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
      final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

      return FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 18, vertical: keyboardOpen ? 120 : 220),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x10000000) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: primaryOrWhite, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.transparent
                        : const Color.fromARGB(255, 202, 211, 225),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white : const Color(0xFFCAD3E1),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: 1,
                    style: TextStyle(color: primaryOrWhite, fontSize: AppFonts.s16),
                    decoration: InputDecoration(
                      hintText: context.tr('flightNumber'),
                      hintStyle: TextStyle(
                        color: isDark ? const Color(0xFFB9C1D4) : const Color(0xFF7F8897),
                        fontSize: AppFonts.s16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onSubmitted: (_) => Navigator.pop(context, controller.text),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, controller.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('apply'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<List<String>?> showLoDialog(
  BuildContext context, {
  required List<String> initialItems,
}) {
  return showDialog<List<String>>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (context) {
      final rows = _parseLoRows(initialItems);
      var nextId = 1;
      for (final row in rows) {
        if (row.id >= nextId) nextId = row.id + 1;
      }

      return StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

          return FlightPopupOverlay(
            child: Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 18),
              backgroundColor: Colors.transparent,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 344),
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: primaryOrWhite, width: 1.2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 240),
                            child: SingleChildScrollView(
                              child: Column(
                                children: rows.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final row = entry.value;
                                  final canDelete = index > 0;

                                  return Padding(
                                    key: ValueKey(row.id),
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 22,
                                          child: Text(
                                            'LO',
                                            style: TextStyle(
                                              color: primaryOrWhite,
                                              fontSize: AppFonts.s29 / 2,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        _LoNumberInput(
                                          value: row.hours,
                                          hint: context.tr('loHours'),
                                          onChanged: (value) => row.hours = value,
                                          textColor: primaryOrWhite,
                                          borderColor: primaryOrWhite,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          ':',
                                          style: TextStyle(
                                            color: isDark ? Colors.white : const Color(0xFFFF8A1F),
                                            fontWeight: FontWeight.w700,
                                            fontSize: AppFonts.s17,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        _LoNumberInput(
                                          value: row.minutes,
                                          hint: context.tr('loMinutes'),
                                          onChanged: (value) => row.minutes = value,
                                          textColor: primaryOrWhite,
                                          borderColor: primaryOrWhite,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: _LoTypeInput(
                                            type: row.type,
                                            onChanged: (value) =>
                                                setState(() => row.type = value),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        canDelete
                                            ? InkWell(
                                                onTap: () => setState(() => rows.remove(row)),
                                                child: const Icon(
                                                  Icons.delete_outline,
                                                  size: 22,
                                                  color: Color(0xFFFF2E2E),
                                                ),
                                              )
                                            : const SizedBox(width: 22),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () => setState(() {
                                rows.add(_LoRowData(
                                  id: nextId++,
                                  hours: '24',
                                  minutes: '00',
                                  type: 'Inter',
                                ));
                              }),
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  border: Border.all(color: primaryOrWhite),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Icon(Icons.add, color: primaryOrWhite, size: 20),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: 162,
                            height: 30,
                            child: ElevatedButton(
                              onPressed: () {
                                final values = rows
                                    .map(_formatLoRow)
                                    .whereType<String>()
                                    .toList();
                                Navigator.pop(context, values);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: Text(
                                context.tr('apply'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: AppFonts.s14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D121F),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 1.5),
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

// ─── Private helpers ──────────────────────────────────────────────────────────

String _resolveInitialAirportOption(List<String> options, String initial) {
  final text = initial.trim().toUpperCase();
  if (text.isEmpty) return options.first;
  final matched = options.firstWhere(
    (option) => option.toUpperCase() == text,
    orElse: () => '',
  );
  return matched.isNotEmpty ? matched : options.first;
}

int _parseTimePart(String raw, {required int max, required int fallback}) {
  final match = RegExp(r'\d+').firstMatch(raw.trim());
  final parsed = int.tryParse(match?.group(0) ?? '');
  if (parsed == null) return fallback;
  if (parsed < 0) return 0;
  if (parsed > max) return max;
  return parsed;
}

// ─── Fly-type picker ──────────────────────────────────────────────────────────

class _FlyTypePickerDialog extends StatefulWidget {
  const _FlyTypePickerDialog({required this.initial});
  final String initial;

  @override
  State<_FlyTypePickerDialog> createState() => _FlyTypePickerDialogState();
}

class _FlyTypePickerDialogState extends State<_FlyTypePickerDialog> {
  late final Set<String> _selectedTypes;

  @override
  void initState() {
    super.initState();
    _selectedTypes = widget.initial
        .split(',')
        .map((e) => e.trim().toUpperCase())
        .where((e) => ['TVL', 'CO'].contains(e))
        .toSet();
    
    if (_selectedTypes.isEmpty) {
      _selectedTypes.add('TVL');
    }
  }

  void _toggle(String type) {
    setState(() {
      if (_selectedTypes.contains(type)) {
        if (_selectedTypes.length > 1) {
          _selectedTypes.remove(type);
        }
      } else {
        _selectedTypes.add(type);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    const panelColor = Colors.transparent;
    final optionsPanel = isDark ? const Color(0xFF2B65C9) : const Color(0xFF2F6FD8);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: null,
            child: BackdropFilter(
              filter: flightPopupBlur(),
              child: Container(color: flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: const Alignment(0.72, -0.08),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 17, left: 18, right: 18, bottom: 17),
                  child: Container(
                    width: 110,
                    padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                    decoration: BoxDecoration(
                      color: panelColor,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: primaryOrWhite, width: 1.2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('flyType'),
                          style: TextStyle(
                            color: primaryOrWhite,
                            fontSize: AppFonts.s33 / 2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: optionsPanel,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Column(
                            children: ['TVL', 'CO']
                                .map((option) => InkWell(
                                      onTap: () => _toggle(option),
                                      child: SizedBox(
                                        height: 34,
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                option,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: AppFonts.s30 / 2,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              width: 16,
                                              height: 16,
                                              margin: const EdgeInsets.symmetric(horizontal: 10),
                                              decoration: BoxDecoration(
                                                border: Border.all(color: Colors.white),
                                                borderRadius: BorderRadius.circular(2),
                                                color: Colors.transparent,
                                              ),
                                              child: _selectedTypes.contains(option)
                                                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 33,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, _selectedTypes.join(', ')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              context.tr('submit'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFonts.s31 / 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 24),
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
}

// ─── Airport picker ───────────────────────────────────────────────────────────

class _AirportPickerDialog extends StatefulWidget {
  const _AirportPickerDialog({
    required this.title,
    required this.options,
    required this.initialAirport,
    required this.alignment,
  });

  final String title;
  final List<String> options;
  final String initialAirport;
  final Alignment alignment;

  @override
  State<_AirportPickerDialog> createState() => _AirportPickerDialogState();
}

class _AirportPickerDialogState extends State<_AirportPickerDialog> {
  late String _selectedAirport;
  late TextEditingController _searchController;
  late List<String> _filteredOptions;

  @override
  void initState() {
    super.initState();
    _selectedAirport = widget.initialAirport;
    _searchController = TextEditingController();
    _updateFilteredOptions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilteredOptions() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredOptions = widget.options.take(6).toList();
    } else {
      _filteredOptions = widget.options
          .where((option) => option.toLowerCase().contains(query))
          .take(6)
          .toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    const panelColor = Colors.transparent;
    final optionsPanel = isDark ? const Color(0xFF2B65C9) : const Color(0xFF2F6FD8);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: null,
            child: BackdropFilter(
              filter: flightPopupBlur(),
              child: Container(color: flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 17, left: 18, right: 18, bottom: 17),
                  child: Container(
                    width: 140,
                    padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                    decoration: BoxDecoration(
                      color: panelColor,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: primaryOrWhite, width: 1.2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            color: primaryOrWhite,
                            fontSize: AppFonts.s33 / 2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 128,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBackground : Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => _updateFilteredOptions(),
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              border: InputBorder.none,
                              hintText: context.tr('findMoreResults'),
                              hintStyle: TextStyle(
                                fontSize: 10,
                                color: isDark ? Colors.white : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          decoration: BoxDecoration(
                            color: optionsPanel,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Column(
                            children: _filteredOptions
                                .map((option) => InkWell(
                                      onTap: () => setState(() => _selectedAirport = option),
                                      child: SizedBox(
                                        height: 34,
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                option,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: AppFonts.s13,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Container(
                                              width: 16,
                                              height: 16,
                                              margin: const EdgeInsets.symmetric(horizontal: 10),
                                              decoration: BoxDecoration(
                                                border: Border.all(color: Colors.white),
                                                borderRadius: BorderRadius.circular(2),
                                                color: Colors.transparent,
                                              ),
                                              child: _selectedAirport == option
                                                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 33,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, _selectedAirport),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              context.tr('submit'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFonts.s31 / 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 24),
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
}

// ─── Time picker ─────────────────────────────────────────────────────────────

class _ReportTimeValue {
  const _ReportTimeValue({required this.hour, required this.minute});
  final int hour;
  final int minute;
}

class _ReportTimePickerDialog extends StatefulWidget {
  const _ReportTimePickerDialog({required this.initialHour, required this.initialMinute});
  final int initialHour;
  final int initialMinute;

  @override
  State<_ReportTimePickerDialog> createState() => _ReportTimePickerDialogState();
}

class _ReportTimePickerDialogState extends State<_ReportTimePickerDialog> {
  late int _hour;
  late int _minute;
  late final TextEditingController _hourController;
  late final TextEditingController _minuteController;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialHour;
    _minute = widget.initialMinute;
    _hourController = TextEditingController(text: _fmt(_hour));
    _minuteController = TextEditingController(text: _fmt(_minute));
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  String _fmt(int value) => value.toString().padLeft(2, '0');

  void _syncControllers() {
    final hourText = _fmt(_hour);
    if (_hourController.text != hourText) {
      _hourController.value = TextEditingValue(
        text: hourText,
        selection: TextSelection.collapsed(offset: hourText.length),
      );
    }
    final minuteText = _fmt(_minute);
    if (_minuteController.text != minuteText) {
      _minuteController.value = TextEditingValue(
        text: minuteText,
        selection: TextSelection.collapsed(offset: minuteText.length),
      );
    }
  }

  void _updateHourFromText(String raw) {
    setState(() => _hour = (int.tryParse(raw) ?? 0).clamp(0, 23));
  }

  void _updateMinuteFromText(String raw) {
    setState(() => _minute = (int.tryParse(raw) ?? 0).clamp(0, 59));
  }

  void _changeHour(int delta) {
    setState(() => _hour = (_hour + delta).clamp(0, 23));
    _syncControllers();
  }

  void _changeMinute(int delta) {
    setState(() => _minute = (_minute + delta).clamp(0, 59));
    _syncControllers();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: null,
            child: BackdropFilter(
              filter: flightPopupBlur(),
              child: Container(color: flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.04),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.all(17),
                  child: Container(
                    width: 132,
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: primaryOrWhite, width: 1.2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('reportTime'),
                          style: TextStyle(
                            color: primaryOrWhite,
                            fontSize: AppFonts.s33 / 2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _TimeStepper(
                              controller: _hourController,
                              onChanged: _updateHourFromText,
                              onIncrement: () => _changeHour(1),
                              onDecrement: () => _changeHour(-1),
                              autofocus: true,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              ':',
                              style: TextStyle(
                                color: isDark ? Colors.white : const Color(0xFFFF8A1F),
                                fontSize: AppFonts.s16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _TimeStepper(
                              controller: _minuteController,
                              onChanged: _updateMinuteFromText,
                              onIncrement: () => _changeMinute(1),
                              onDecrement: () => _changeMinute(-1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 31,
                          width: 108,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(
                              context,
                              _ReportTimeValue(hour: _hour, minute: _minute),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.access_time_rounded, color: Colors.white, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  context.tr('submit'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: AppFonts.s15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 24),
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
}

class _TimeStepper extends StatelessWidget {
  const _TimeStepper({
    required this.controller,
    required this.onChanged,
    required this.onIncrement,
    required this.onDecrement,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

    return Container(
      width: 32,
      height: 72,
      decoration: BoxDecoration(
        border: Border.all(color: primaryOrWhite),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        children: [
          _StepperButton(icon: Icons.add, onTap: onIncrement, topRounded: true),
          Expanded(
            child: Center(
              child: SizedBox(
                width: double.infinity,
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  autofocus: autofocus,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  onChanged: onChanged,
                  style: TextStyle(
                    color: primaryOrWhite,
                    fontSize: AppFonts.s16,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
          _StepperButton(icon: Icons.remove, onTap: onDecrement, bottomRounded: true),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
    this.topRounded = false,
    this.bottomRounded = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool topRounded;
  final bool bottomRounded;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 20,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(topRounded ? 6 : 0),
            topRight: Radius.circular(topRounded ? 6 : 0),
            bottomLeft: Radius.circular(bottomRounded ? 6 : 0),
            bottomRight: Radius.circular(bottomRounded ? 6 : 0),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

// ─── Date picker ─────────────────────────────────────────────────────────────

class _FlightDatePickerDialog extends StatefulWidget {
  const _FlightDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_FlightDatePickerDialog> createState() => _FlightDatePickerDialogState();
}

class _FlightDatePickerDialogState extends State<_FlightDatePickerDialog> {
  late DateTime _visibleMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _visibleMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  int get _daysInMonth =>
      DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;

  int get _leadingEmptyCells {
    final firstWeekday = DateTime(_visibleMonth.year, _visibleMonth.month, 1).weekday;
    return firstWeekday % 7;
  }

  bool get _canGoPrevious {
    final prev = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    return !DateTime(prev.year, prev.month, 1).isBefore(
      DateTime(widget.firstDate.year, widget.firstDate.month, 1),
    );
  }

  bool get _canGoNext {
    final next = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    return !DateTime(next.year, next.month, 1).isAfter(
      DateTime(widget.lastDate.year, widget.lastDate.month, 1),
    );
  }

  void _goPreviousMonth() {
    if (!_canGoPrevious) return;
    setState(() => _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1));
  }

  void _goNextMonth() {
    if (!_canGoNext) return;
    setState(() => _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1));
  }

  bool _isSelectable(DateTime value) {
    final dateOnly = DateTime(value.year, value.month, value.day);
    final first = DateTime(widget.firstDate.year, widget.firstDate.month, widget.firstDate.day);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month, widget.lastDate.day);
    return !dateOnly.isBefore(first) && !dateOnly.isAfter(last);
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final localeCode = Localizations.localeOf(context).toString();
    final monthLabel = DateFormat('MMMM', localeCode).format(_visibleMonth);
    final dayCount = _leadingEmptyCells + _daysInMonth;

    return FlightPopupOverlay(
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: primaryOrWhite, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _DateNavButton(
                    icon: Icons.chevron_left,
                    enabled: _canGoPrevious,
                    onTap: _goPreviousMonth,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        monthLabel,
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontSize: AppFonts.s16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  _DateNavButton(
                    icon: Icons.chevron_right,
                    enabled: _canGoNext,
                    onTap: _goNextMonth,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 8,
                children: List.generate(dayCount, (index) {
                  if (index < _leadingEmptyCells) {
                    return const SizedBox(width: 28, height: 28);
                  }
                  final day = index - _leadingEmptyCells + 1;
                  final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
                  final selectable = _isSelectable(date);
                  final selected = _selectedDate != null && _isSameDate(_selectedDate!, date);

                  return GestureDetector(
                    onTap: selectable ? () => setState(() => _selectedDate = date) : null,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: selected
                          ? const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            )
                          : null,
                      alignment: Alignment.center,
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: !selectable
                              ? const Color(0xFFB8C2D9)
                              : selected
                              ? Colors.white
                              : primaryOrWhite,
                          fontSize: AppFonts.s15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: ElevatedButton(
                  onPressed: _selectedDate == null
                      ? null
                      : () => Navigator.of(context).pop(_selectedDate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    context.tr('apply'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFonts.s14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    context.tr('cancel'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFonts.s14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateNavButton extends StatelessWidget {
  const _DateNavButton({required this.icon, required this.enabled, required this.onTap});
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : const Color(0xFF9FB8EA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ─── LO dialog helpers ────────────────────────────────────────────────────────

class _LoRowData {
  _LoRowData({required this.id, required this.hours, required this.minutes, required this.type});
  final int id;
  String hours;
  String minutes;
  String type;
}

class _LoNumberInput extends StatelessWidget {
  const _LoNumberInput({
    required this.value,
    required this.hint,
    required this.onChanged,
    this.textColor,
    this.borderColor,
  });

  final String value;
  final String hint;
  final ValueChanged<String> onChanged;
  final Color? textColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 36,
      child: TextFormField(
        initialValue: value,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        style: TextStyle(
          color: textColor ?? AppColors.primary,
          fontSize: AppFonts.s14,
          fontWeight: FontWeight.w600,
        ),
        onChanged: (value) => onChanged(value.replaceAll(RegExp(r'[^0-9]'), '')),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF7A8597), fontSize: AppFonts.s13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: borderColor ?? AppColors.primary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: borderColor ?? AppColors.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: borderColor ?? AppColors.primary),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          isDense: true,
        ),
      ),
    );
  }
}

class _LoTypeInput extends StatelessWidget {
  const _LoTypeInput({required this.type, required this.onChanged});
  final String type;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = type == 'Inter' ? 'Inter' : 'Dom';
    final shortDomestic = context.tr('loTypeDom');
    final shortInternational = context.tr('loTypeInter');
    final selectedColor = selected == 'Inter' ? const Color(0xFFFF2E2E) : const Color(0xFFFF8A1F);
    return Container(
      height: 36,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: isDark ? Colors.white : AppColors.primary),
        borderRadius: BorderRadius.circular(9),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: isDark ? Colors.white : AppColors.primary,
            size: 22,
          ),
          style: TextStyle(
            color: selectedColor,
            fontSize: AppFonts.s14,
            fontWeight: FontWeight.w700,
          ),
          dropdownColor: isDark ? const Color(0xFF040404) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          selectedItemBuilder: (context) => [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                shortDomestic,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFF8A1F),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                shortInternational,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFF2E2E),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          items: [
            DropdownMenuItem(
              value: 'Dom',
              child: Text(
                context.tr('loTypeDomestic'),
                style: const TextStyle(
                  color: Color(0xFFFF8A1F),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            DropdownMenuItem(
              value: 'Inter',
              child: Text(
                context.tr('loTypeInternational'),
                style: const TextStyle(
                  color: Color(0xFFFF2E2E),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

List<_LoRowData> _parseLoRows(List<String> initialItems) {
  final source = initialItems.isEmpty ? const ['24:00 Inter'] : initialItems;
  final rows = <_LoRowData>[];
  var id = 1;

  for (final value in source) {
    final text = value.trim();
    final match = RegExp(r'(\d+)\s*[:.]\s*(\d+)').firstMatch(text);
    final hours = match?.group(1) ?? '24';
    final minutes = match?.group(2) ?? '00';
    final remaining = match == null ? text : text.substring(match.end).trim();
    final type = _normalizeLoType(remaining);
    rows.add(_LoRowData(id: id++, hours: hours, minutes: minutes, type: type));
  }

  return rows.isEmpty
      ? [_LoRowData(id: 1, hours: '24', minutes: '00', type: 'Inter')]
      : rows;
}

String _normalizeLoType(String value) {
  final text = value.toLowerCase();
  if (text.contains('inter') || text.contains('دول')) return 'Inter';
  return 'Dom';
}

String? _formatLoRow(_LoRowData row) {
  final hour = _normalizeLoNumber(row.hours, max: 999);
  final minute = _normalizeLoNumber(row.minutes, max: 59);
  if (hour == null && minute == null) return null;
  final hh = (hour ?? 0).toString().padLeft(2, '0');
  final mm = (minute ?? 0).toString().padLeft(2, '0');
  final type = row.type == 'Inter' ? 'Inter' : 'Dom';
  return '$hh:$mm $type';
}

int? _normalizeLoNumber(String value, {required int max}) {
  final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
  if (parsed == null) return null;
  if (parsed < 0) return 0;
  if (parsed > max) return max;
  return parsed;
}

Future<bool?> showDeleteTripConfirmDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
      return FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151A22) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: primaryOrWhite, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.redAccent,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('deleteTripConfirmTitle'),
                  style: TextStyle(
                    color: primaryOrWhite,
                    fontSize: AppFonts.s18,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('deleteTripConfirmMessage'),
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: AppFonts.s14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(
                        context.tr('cancel'),
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        context.tr('delete'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
