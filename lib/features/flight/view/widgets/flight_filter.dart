import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import 'flight_dialogs.dart';

class FlightFilterSection extends StatelessWidget {
  const FlightFilterSection({
    super.key,
    required this.isDark,
    required this.airports,
    required this.filterFlyTypes,
    required this.filterLegs,
    required this.filterOfferAirport,
    required this.filterAskAirport,
    required this.filterFromDate,
    required this.filterToDate,
    required this.onFlyTypesChanged,
    required this.onLegsChanged,
    required this.onOfferAirportChanged,
    required this.onAskAirportChanged,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.onSubmit,
    required this.onClear,
  });

  final bool isDark;
  final List<String> airports;
  final List<String> filterFlyTypes;
  final List<String> filterLegs;
  final String filterOfferAirport;
  final String filterAskAirport;
  final String filterFromDate;
  final String filterToDate;
  final ValueChanged<List<String>> onFlyTypesChanged;
  final ValueChanged<List<String>> onLegsChanged;
  final ValueChanged<String> onOfferAirportChanged;
  final ValueChanged<String> onAskAirportChanged;
  final ValueChanged<String> onFromDateChanged;
  final ValueChanged<String> onToDateChanged;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final divider = isDark ? Colors.white24 : Colors.black26;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FieldChip(
              width: 120,
              label: filterFlyTypes.isEmpty
                  ? context.tr('flyType')
                  : filterFlyTypes.join(','),
              withChevron: true,
              onTap: () async {
                final res = await _showMultiSelectDialog(
                  context,
                  title: context.tr('flyType'),
                  options: const ['TVL', 'CO'],
                  initialSelected: filterFlyTypes,
                  alignment: const AlignmentDirectional(-0.56, -0.4),
                );
                if (res != null) onFlyTypesChanged(res);
              },
            ),
            FieldChip(
              width: 120,
              label: filterLegs.isEmpty ? context.tr('legs') : filterLegs.first,
              withChevron: true,
              onTap: () async {
                final initial = filterLegs.isEmpty
                    ? 6
                    : (int.tryParse(filterLegs.first) ?? 6);
                final res = await _showLegsSliderDialog(
                  context,
                  title: context.tr('legs'),
                  initialValue: initial,
                  alignment: const AlignmentDirectional(0.56, -0.4),
                );
                if (res != null) onLegsChanged([res.toString()]);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(color: divider),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ActionPill(context.tr('offer')),
            ActionPill(context.tr('ask')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FieldChip(
              width: 108,
              label: filterOfferAirport.isEmpty
                  ? context.tr('destination')
                  : filterOfferAirport,
              withChevron: true,
              onTap: () async {
                final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                final offerOptions = buildOfferAirportOptions(baseAirports);
                final res = await showAirportDialog(
                  context,
                  title: context.tr('offerAirport'),
                  options: offerOptions,
                  initial: filterOfferAirport,
                  alignment: const Alignment(-0.56, 0.06),
                );
                if (res != null) onOfferAirportChanged(res);
              },
            ),
            FieldChip(
              width: 108,
              label: filterAskAirport.isEmpty
                  ? context.tr('destination')
                  : filterAskAirport,
              withChevron: true,
              onTap: () async {
                final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                final askOptions = buildAskAirportOptions(baseAirports);
                final res = await showAirportDialog(
                  context,
                  title: context.tr('askAirport'),
                  options: askOptions,
                  initial: filterAskAirport,
                  alignment: const Alignment(0.56, 0.06),
                );
                if (res != null) onAskAirportChanged(res);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(color: divider),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  context.tr('from'),
                  style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                FieldChip(
                  width: 90,
                  label: filterFromDate.isEmpty ? context.tr('date') : filterFromDate,
                  leading: Icons.calendar_month_outlined,
                  onTap: () async {
                    final val = await showFlightDateDialog(context, initial: filterFromDate);
                    if (val != null) onFromDateChanged(val);
                  },
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  context.tr('to'),
                  style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                FieldChip(
                  width: 90,
                  label: filterToDate.isEmpty ? context.tr('date') : filterToDate,
                  leading: Icons.calendar_month_outlined,
                  onTap: () async {
                    final val = await showFlightDateDialog(context, initial: filterToDate);
                    if (val != null) onToDateChanged(val);
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            FilledButton(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                side: BorderSide(
                  color: isDark ? Colors.white : AppColors.primary,
                  width: 1.2,
                ),
              ),
              child: Text(
                context.tr('submit'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFonts.s14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onClear,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B45),
                shape: const StadiumBorder(),
                side: BorderSide(
                  color: isDark ? Colors.white : const Color(0xFFFF3B45),
                  width: 1.2,
                ),
              ),
              child: Text(
                context.tr('clear'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFonts.s14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Multi-select dialog ──────────────────────────────────────────────────────

Future<List<String>?> _showMultiSelectDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  required List<String> initialSelected,
  AlignmentGeometry alignment = const AlignmentDirectional(0, 0),
}) async {
  return showDialog<List<String>>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _MultiSelectDialogContent(
      title: title,
      options: options,
      initialSelected: initialSelected,
      alignment: alignment,
    ),
  );
}

class _MultiSelectDialogContent extends StatefulWidget {
  const _MultiSelectDialogContent({
    required this.title,
    required this.options,
    required this.initialSelected,
    required this.alignment,
  });

  final String title;
  final List<String> options;
  final List<String> initialSelected;
  final AlignmentGeometry alignment;

  @override
  State<_MultiSelectDialogContent> createState() => _MultiSelectDialogContentState();
}

class _MultiSelectDialogContentState extends State<_MultiSelectDialogContent> {
  late List<String> _selectedOptions;

  @override
  void initState() {
    super.initState();
    _selectedOptions = List.from(widget.initialSelected);
  }

  void _toggleOption(String option) {
    setState(() {
      if (_selectedOptions.contains(option)) {
        _selectedOptions.remove(option);
      } else {
        _selectedOptions.add(option);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final optionsPanel = isDark ? const Color(0xFF2B65C9) : AppColors.primary;
    final headerPanel = isDark ? Colors.transparent : const Color(0xFFE9F0FD);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
                    width: 120,
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.transparent : Colors.white,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: primaryOrWhite, width: 1.2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: headerPanel,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.title,
                            style: TextStyle(
                              color: primaryOrWhite,
                              fontSize: AppFonts.s30 / 2,
                              fontWeight: FontWeight.w500,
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
                            children: widget.options.map((option) {
                              final isSelected = _selectedOptions.contains(option);
                              return InkWell(
                                onTap: () => _toggleOption(option),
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
                                          color: isSelected ? Colors.white : Colors.transparent,
                                        ),
                                        child: isSelected
                                            ? const Icon(Icons.check, size: 12, color: AppColors.primary)
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 33,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, _selectedOptions),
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

// ─── Legs slider dialog ───────────────────────────────────────────────────────

Future<int?> _showLegsSliderDialog(
  BuildContext context, {
  required String title,
  required int initialValue,
  AlignmentGeometry alignment = const AlignmentDirectional(0, 0),
}) async {
  return showDialog<int>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _LegsSliderDialogContent(
      title: title,
      initialValue: initialValue,
      alignment: alignment,
    ),
  );
}

class _LegsSliderDialogContent extends StatefulWidget {
  const _LegsSliderDialogContent({
    required this.title,
    required this.initialValue,
    required this.alignment,
  });

  final String title;
  final int initialValue;
  final AlignmentGeometry alignment;

  @override
  State<_LegsSliderDialogContent> createState() => _LegsSliderDialogContentState();
}

class _LegsSliderDialogContentState extends State<_LegsSliderDialogContent> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    const orange = Color(0xFFFF8A1F);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
                    width: 280,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF151A22) : Colors.white,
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
                            fontSize: AppFonts.s30 / 2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('0', style: const TextStyle(color: orange, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Text('10', style: const TextStyle(color: orange, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: orange,
                            inactiveTrackColor: orange.withValues(alpha: 0.3),
                            thumbColor: orange,
                            overlayColor: orange.withValues(alpha: 0.2),
                            valueIndicatorColor: orange,
                            valueIndicatorTextStyle: const TextStyle(color: Colors.white),
                            showValueIndicator: ShowValueIndicator.onDrag,
                            thumbShape: _CustomSliderThumb(_value.toInt().toString(), orange),
                            trackHeight: 2,
                          ),
                          child: Slider(
                            value: _value,
                            min: 0,
                            max: 10,
                            divisions: 10,
                            onChanged: (val) => setState(() => _value = val),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, _value.toInt()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              context.tr('submit'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFonts.s16,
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
                        color: const Color(0xFF2F6FD8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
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

class _CustomSliderThumb extends SliderComponentShape {
  final String value;
  final Color color;
  const _CustomSliderThumb(this.value, this.color);

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection? textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 14, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: this.value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: textDirection,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }
}

class FieldChip extends StatelessWidget {
  const FieldChip({
    super.key,
    this.width = 96,
    required this.label,
    this.onTap,
    this.withChevron = false,
    this.trailingPlus = false,
    this.leading,
    this.isRequired = false,
  });
  final double width;
  final String label;
  final VoidCallback? onTap;
  final bool withChevron;
  final bool trailingPlus;
  final IconData? leading;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? (label == 'OFF' ? const Color(0xFFFF8A1F) : Colors.white)
        : AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isDark ? Colors.white : AppColors.primary),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              Icon(leading, size: 18, color: isDark ? Colors.white : AppColors.primary),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: isRequired
                      ? const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: Color(0xFFFF3B45),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ]
                      : null,
                ),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: labelColor, fontSize: AppFonts.s13),
              ),
            ),
            if (trailingPlus)
              Icon(Icons.add, size: 18, color: isDark ? Colors.white : AppColors.primary),
            if (withChevron)
              Icon(Icons.keyboard_arrow_down, size: 18, color: isDark ? Colors.white : AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class ActionPill extends StatelessWidget {
  const ActionPill(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: AppFonts.s15,
        ),
      ),
    );
  }
}
