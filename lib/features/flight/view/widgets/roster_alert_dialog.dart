import 'package:flutter/material.dart';

class RosterAlertBottomSheet extends StatefulWidget {
  const RosterAlertBottomSheet({super.key});

  @override
  State<RosterAlertBottomSheet> createState() => _RosterAlertBottomSheetState();
}

class _RosterAlertBottomSheetState extends State<RosterAlertBottomSheet> {
  bool _isLayover = false;
  RangeValues _layoverRange = const RangeValues(30, 70);
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Mock list of airport codes
  final List<String> _airports = [
    'KFC', 'RUH', 'JED', 'DMM', 'MED', 'DXB', 'LHR', 'CDG', 'JFK', 'CAI', 'IST', 'FRA', 'SIN', 'HND', 'AMM'
  ];

  // Map to store toggle states
  final Map<String, bool> _toggledAirports = {};

  @override
  void initState() {
    super.initState();
    // Initialize toggles: first two are true, rest false to match video
    _toggledAirports['KFC'] = true;
    _toggledAirports['RUH'] = true;
    for (var code in _airports) {
      _toggledAirports.putIfAbsent(code, () => false);
    }
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toUpperCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    setState(() {
      _isLayover = false;
      _layoverRange = const RangeValues(30, 70);
      _searchController.clear();
      _searchQuery = '';
      _toggledAirports.updateAll((key, value) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredAirports = _airports
        .where((code) => code.contains(_searchQuery))
        .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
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
            // Title & Close Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Alert',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Segmented layover tab toggle
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _isLayover = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        height: 38,
                        decoration: BoxDecoration(
                          color: !_isLayover ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'No layover',
                          style: TextStyle(
                            color: !_isLayover ? const Color(0xFF2F6FD8) : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _isLayover = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        height: 38,
                        decoration: BoxDecoration(
                          color: _isLayover ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Layover',
                          style: TextStyle(
                            color: _isLayover ? const Color(0xFF2F6FD8) : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Slider (only when Layover is selected)
            if (_isLayover) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('0', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        rangeThumbShape: TextRangeSliderThumbShape(values: _layoverRange),
                        activeTrackColor: Colors.white,
                        inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                        trackHeight: 3,
                      ),
                      child: RangeSlider(
                        values: _layoverRange,
                        min: 0,
                        max: 150,
                        divisions: 150,
                        onChanged: (values) {
                          setState(() {
                            _layoverRange = values;
                          });
                        },
                      ),
                    ),
                  ),
                  const Text('150', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
            
            const SizedBox(height: 20),

            // Search Bar
            Container(
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.white54, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Colors.white30, fontSize: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _searchController.clear(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          color: Color(0xFF2F6FD8),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // List of Airport Toggles
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 220),
                child: filteredAirports.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'No airports found',
                            style: TextStyle(color: Colors.white30, fontSize: 14),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filteredAirports.length,
                        separatorBuilder: (context, index) => Divider(
                          color: Colors.white.withValues(alpha: 0.1),
                          height: 1,
                        ),
                        itemBuilder: (context, index) {
                          final code = filteredAirports[index];
                          final isToggled = _toggledAirports[code] ?? false;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  code,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Switch(
                                  value: isToggled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: const Color(0xFF2F6FD8),
                                  inactiveThumbColor: Colors.white54,
                                  inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                                  onChanged: (value) {
                                    setState(() {
                                      _toggledAirports[code] = value;
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Bottom action buttons: Submit (large blue) and Clear all (small red)
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 44,
                    child: FilledButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Alert parameters saved!'),
                            backgroundColor: Color(0xFF2F6FD8),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2F6FD8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      child: const Text(
                        'Submit',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 44,
                    child: FilledButton(
                      onPressed: _clearAll,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE51C23),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'Clear all',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TextRangeSliderThumbShape extends RangeSliderThumbShape {
  final RangeValues values;
  const TextRangeSliderThumbShape({required this.values});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(38, 22);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool isOnTop = false,
    bool isPressed = false,
    required SliderThemeData sliderTheme,
    TextDirection textDirection = TextDirection.ltr,
    Thumb thumb = Thumb.start,
  }) {
    final Canvas canvas = context.canvas;
    final Paint paint = Paint()..color = Colors.white;
    final rect = Rect.fromCenter(center: center, width: 38, height: 22);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(11));
    canvas.drawRRect(rrect, paint);

    final value = thumb == Thumb.start ? values.start : values.end;
    final textSpan = TextSpan(
      style: const TextStyle(
        color: Color(0xFF2F6FD8),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      text: '${value.round()}',
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );
  }
}
