import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../data/models/publish_trip_request.dart';

class RosterNewSwapView extends StatefulWidget {
  final VoidCallback onCancel;
  final ValueChanged<PublishTripRequest> onSubmit;

  const RosterNewSwapView({
    super.key,
    required this.onCancel,
    required this.onSubmit,
  });

  @override
  State<RosterNewSwapView> createState() => _RosterNewSwapViewState();
}

class _RosterNewSwapViewState extends State<RosterNewSwapView> {
  // Default to Destination so the form matches design videos immediately.
  String? _offerType = 'Destination';
  String? _askType = 'Destination';

  // Form values
  String _offerDest = 'Destination';
  String _offerRoute = 'Route';
  String _offerDate = 'Date';
  String _offerLayover = 'Layover';
  String _offerReportTime = 'Report time';

  String _askDest = 'Destination';
  String _askRoute = 'Route';
  String _askDate = 'Date';
  String _askLayover = 'Layover';

  String _imageLabel = 'Image +';

  String _willingToFly = 'Willing to fly +';
  final TextEditingController _detailsController = TextEditingController();

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showAllOfferFields = _offerType == 'Destination';
    final showAllAskFields = _askType == 'Destination';
    final showWillingToFly = _offerType == 'Destination';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column (OFFER)
            Expanded(
              child: Column(
                children: [
                  _buildHeaderTab('OFFER'),
                  const SizedBox(height: 12),
                  _buildSelectField(
                    label: _offerType ?? 'Offer type',
                    isRequired: _offerType == null,
                    onTap: () => _showTypePicker(isOffer: true),
                  ),
                  if (_offerType != null) ...[
                    const SizedBox(height: 10),
                    if (showAllOfferFields) ...[
                      _buildSelectField(
                        label: _offerDest,
                        onTap: () => _showListPicker(
                          'Destination',
                          (val) => setState(() => _offerDest = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _offerRoute,
                        isRequired: _offerRoute == 'Route',
                        onTap: () => _showListPicker(
                          'Route',
                          (val) => setState(() => _offerRoute = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _offerDate,
                        isRequired: _offerDate == 'Date',
                        icon: Icons.calendar_today_outlined,
                        onTap: () => _showDatePicker(
                          'Date',
                          (val) => setState(() => _offerDate = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _offerLayover,
                        icon: Icons.access_time,
                        onTap: () => _showSliderPicker(
                          'Layover / total hours',
                          (val) => setState(() => _offerLayover = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _offerReportTime,
                        icon: Icons.access_time,
                        onTap: () => _showTimePicker(
                          'Report time',
                          (val) => setState(() => _offerReportTime = val),
                        ),
                      ),
                    ] else ...[
                      _buildSelectField(
                        label: _offerDate,
                        isRequired: _offerDate == 'Date',
                        icon: Icons.calendar_today_outlined,
                        onTap: () => _showDatePicker(
                          'Date',
                          (val) => setState(() => _offerDate = val),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            // Center Column (FOR)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                'FOR',
                style: TextStyle(
                  color: Color(0xFFFE8B1E),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),

            // Right Column (ASK)
            Expanded(
              child: Column(
                children: [
                  _buildHeaderTab('ASK'),
                  const SizedBox(height: 12),
                  _buildSelectField(
                    label: _askType ?? 'Ask type',
                    isRequired: _askType == null,
                    onTap: () => _showTypePicker(isOffer: false),
                  ),
                  if (_askType != null) ...[
                    const SizedBox(height: 10),
                    if (showAllAskFields) ...[
                      _buildSelectField(
                        label: _askDest,
                        onTap: () => _showListPicker(
                          'Destination',
                          (val) => setState(() => _askDest = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _askRoute,
                        isRequired: _askRoute == 'Route',
                        onTap: () => _showListPicker(
                          'Route',
                          (val) => setState(() => _askRoute = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _askDate,
                        isRequired: _askDate == 'Date',
                        icon: Icons.calendar_today_outlined,
                        onTap: () => _showDatePicker(
                          'Date',
                          (val) => setState(() => _askDate = val),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSelectField(
                        label: _askLayover,
                        icon: Icons.access_time,
                        onTap: () => _showSliderPicker(
                          'Layover / total hours',
                          (val) => setState(() => _askLayover = val),
                        ),
                      ),
                    ] else ...[
                      _buildSelectField(
                        label: _askDate,
                        isRequired: _askDate == 'Date',
                        icon: Icons.calendar_today_outlined,
                        onTap: () => _showDatePicker(
                          'Date',
                          (val) => setState(() => _askDate = val),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Image +  → local offline image with report-style checkmark
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              builder: (context) => Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0F172A),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                          child: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(
                        children: [
                          Image.asset(
                            'assets/images/roster_dummy.png',
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFF29C85A),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: const Icon(
                                Icons.done_all,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: FilledButton(
                        onPressed: () {
                          setState(() => _imageLabel = 'Image attached');
                          Navigator.pop(context);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2F6FD8),
                        ),
                        child: const Text('Use image'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            height: 38,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1D3557), width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(
              _imageLabel,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Willing to Fly
        if (showWillingToFly) ...[
          GestureDetector(
            onTap: () => _showWillingToFlyPicker(),
            child: Container(
              height: 38,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1D3557), width: 1.2),
              ),
              alignment: Alignment.center,
              child: Text(
                _willingToFly,
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Write details
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 90),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF1D3557), width: 1.2),
          ),
          child: TextField(
            controller: _detailsController,
            maxLines: 4,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            onChanged: (v) {},
            decoration: const InputDecoration(
              hintText: 'Write details',
              hintStyle: TextStyle(color: Colors.white38, fontSize: 13),
              border: InputBorder.none,
              isCollapsed: true,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Bottom Actions
        Row(
          children: [
            GestureDetector(
              onTap: () {
                if (_offerType == null || _askType == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select Offer type and Ask type!'),
                      backgroundColor: Color(0xFFFF3B30),
                    ),
                  );
                  return;
                }

                String clean(String value, String placeholder) {
                  final v = value.trim();
                  if (v.isEmpty || v == placeholder) return '';
                  return v;
                }

                final offerDest = clean(_offerDest, 'Destination');
                final askDest = clean(_askDest, 'Destination');
                final offerDate = clean(_offerDate, 'Date');
                final askDate = clean(_askDate, 'Date');
                final offerRoute = clean(_offerRoute, 'Route');
                final askRoute = clean(_askRoute, 'Route');
                final offerLayover = clean(_offerLayover, 'Layover');
                final askLayover = clean(_askLayover, 'Layover');
                final reportTime = clean(_offerReportTime, 'Report time');
                final willing = clean(_willingToFly, 'Willing to fly +');
                final details = _detailsController.text.trim();

                final request = PublishTripRequest(
                  offerType: _offerType,
                  askType: _askType,
                  offerDestination: offerDest,
                  askDestination: askDest,
                  departure: offerDest,
                  arrival: askDest,
                  date: offerDate.isNotEmpty ? offerDate : askDate,
                  departureDate: offerDate.isEmpty ? null : offerDate,
                  arrivalDate: askDate.isEmpty ? null : askDate,
                  routeType: offerRoute.isNotEmpty
                      ? offerRoute
                      : (askRoute.isEmpty ? null : askRoute),
                  reportTime: reportTime.isEmpty ? null : reportTime,
                  layoverFrom: offerLayover.isEmpty ? null : offerLayover,
                  layoverTo: askLayover.isEmpty ? null : askLayover,
                  willingToFly: willing.isEmpty ? null : willing,
                  details: details.isEmpty ? null : details,
                  position: 'Captain',
                  imagePath: null, // image picker uses local asset preview only; upload needs a real file path
                );

                widget.onSubmit(request);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F6FD8),
                  borderRadius: BorderRadius.circular(17),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Submit',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: widget.onCancel,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30),
                  borderRadius: BorderRadius.circular(17),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderTab(String label) {
    return Container(
      width: double.infinity,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF2F6FD8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildSelectField({
    required String label,
    bool isRequired = false,
    IconData icon = Icons.keyboard_arrow_down,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 38,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.2),
              color: const Color(0xFF0F172A).withValues(alpha: 0.4),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: label.contains('type') || label == 'Destination' || label == 'Route' || label == 'Date' || label == 'Layover' || label == 'Report time' || label == 'Flight type' || label == 'Legs' || label == 'Wanted trips' || label == 'Excluded trips'
                          ? Colors.white54
                          : Colors.white,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: Colors.white70, size: 18),
              ],
            ),
          ),
          if (isRequired)
            const Positioned(
              top: -2,
              right: -2,
              child: Text(
                '*',
                style: TextStyle(color: Color(0xFFFF4343), fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
        ],
      ),
    );
  }

  // --- Bottom Sheet Pickers ---

  void _showTypePicker({required bool isOffer}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _RadioSelectionSheet(
        title: isOffer ? 'Offer type' : 'Ask type',
        options: const ['Destination', 'Day off', 'Standby', 'Reserve'],
        selected: isOffer ? _offerType : _askType,
        onSelected: (val) {
          setState(() {
            if (isOffer) {
              _offerType = val;
            } else {
              _askType = val;
            }
          });
        },
      ),
    );
  }

  void _showListPicker(String title, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ListSelectionSheet(
        title: title,
        onSelected: onSelected,
      ),
    );
  }

  void _showDatePicker(String title, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _DatePickerSheet(
        title: title,
        onSelected: onSelected,
      ),
    );
  }

  void _showSliderPicker(String title, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _RangeSliderSheet(
        title: title,
        onSelected: onSelected,
      ),
    );
  }

  void _showTimePicker(String title, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _TimeRangeSheet(
        title: title,
        onSelected: onSelected,
      ),
    );
  }

  void _showChecklistPicker(String title, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChecklistSelectionSheet(
        title: title,
        onSelected: onSelected,
      ),
    );
  }

  void _showWantedExcludedPicker(String title, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WantedExcludedSheet(
        title: title,
        onSelected: onSelected,
      ),
    );
  }

  void _showWillingToFlyPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WillingToFlySheet(
        onSelected: (val) {
          setState(() => _willingToFly = val.isEmpty ? 'Willing to fly +' : val);
        },
      ),
    );
  }

  void _showLegsPicker(ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _LegsPickerSheet(onSelected: onSelected),
    );
  }
}

// 1. Radio Selection Bottom Sheet (Offer/Ask type picker)
class _RadioSelectionSheet extends StatelessWidget {
  final String title;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const _RadioSelectionSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...options.map((opt) {
            final isSel = selected == opt;
            return GestureDetector(
              onTap: () {
                onSelected(opt);
                Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(opt, style: const TextStyle(color: Colors.white, fontSize: 15)),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white54, width: 1.5),
                        color: isSel ? const Color(0xFF2F6FD8) : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// 2. Checklist Selection Sheet (Fly Types)
class _ChecklistSelectionSheet extends StatefulWidget {
  final String title;
  final ValueChanged<String> onSelected;

  const _ChecklistSelectionSheet({required this.title, required this.onSelected});

  @override
  State<_ChecklistSelectionSheet> createState() => _ChecklistSelectionSheetState();
}

class _ChecklistSelectionSheetState extends State<_ChecklistSelectionSheet> {
  final Map<String, bool> _values = {
    'JED - CO': false,
    'JED - DHD / TVL': false,
    'RUH - CO': false,
    'RUH - DHD / TVL': false,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          const Text('JED', style: TextStyle(color: Color(0xFFFE8B1E), fontWeight: FontWeight.bold, fontSize: 14)),
          _buildRow('CO', 'JED - CO'),
          _buildRow('DHD / TVL', 'JED - DHD / TVL'),
          
          const SizedBox(height: 12),
          const Text('RUH', style: TextStyle(color: Color(0xFFFE8B1E), fontWeight: FontWeight.bold, fontSize: 14)),
          _buildRow('CO', 'RUH - CO'),
          _buildRow('DHD / TVL', 'RUH - DHD / TVL'),

          const SizedBox(height: 24),
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: () {
                final selected = _values.entries.where((e) => e.value).map((e) => e.key.split(' - ')[1]).toSet().toList();
                widget.onSelected(selected.isEmpty ? widget.title : selected.join(', '));
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FD8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Submit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String key) {
    final val = _values[key] ?? false;
    return GestureDetector(
      onTap: () => setState(() => _values[key] = !val),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white54, width: 1.5),
              ),
              child: val ? const Icon(Icons.check, color: Color(0xFF2F6FD8), size: 14) : null,
            ),
          ],
        ),
      ),
    );
  }
}

// 3. List Selection Bottom Sheet (Destination / Route / Country / Continent)
class _ListSelectionSheet extends StatefulWidget {
  final String title;
  final ValueChanged<String> onSelected;

  const _ListSelectionSheet({required this.title, required this.onSelected});

  @override
  State<_ListSelectionSheet> createState() => _ListSelectionSheetState();
}

class _ListSelectionSheetState extends State<_ListSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _airports = ['KFC', 'DXG', 'RUH', 'JFK', 'LHR', 'CDG', 'JED', 'SIN', 'HND'];
  String _query = '';
  final Set<String> _selectedItems = {};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toUpperCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = _airports.where((a) => a.contains(_query)).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F172A),
          borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Search field
            Container(
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.white54, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Colors.white30, fontSize: 13),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _searchController.clear(),
                    child: const Text('Clear', style: TextStyle(color: Color(0xFF2F6FD8), fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (c, i) => Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final isSel = _selectedItems.contains(item);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSel) {
                            _selectedItems.remove(item);
                          } else {
                            _selectedItems.add(item);
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(item, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white54, width: 1.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: isSel ? const Icon(Icons.check, color: Color(0xFF2F6FD8), size: 14) : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      widget.onSelected(_selectedItems.isEmpty ? widget.title : _selectedItems.join(', '));
                      Navigator.pop(context);
                    },
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2F6FD8)),
                    child: const Text('Submit', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => setState(() => _selectedItems.clear()),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF3B30)),
                    child: const Text('Clear all', style: TextStyle(color: Colors.white)),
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

// 4. Date Picker Bottom Sheet — uses current month (not hardcoded Mar)
class _DatePickerSheet extends StatefulWidget {
  final String title;
  final ValueChanged<String> onSelected;

  const _DatePickerSheet({required this.title, required this.onSelected});

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  int get _daysInMonth => DateUtils.getDaysInMonth(_month.year, _month.month);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthLabel = DateFormat('MMM').format(_month);

    return Container(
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
              Text(
                widget.title,
                style: const TextStyle(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 16),
                onPressed: () {
                  setState(() {
                    _month = DateTime(_month.year, _month.month - 1);
                  });
                },
              ),
              Text(
                monthLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                onPressed: () {
                  setState(() {
                    _month = DateTime(_month.year, _month.month + 1);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: _daysInMonth,
            itemBuilder: (context, index) {
              final day = index + 1;
              final isToday = day == now.day &&
                  _month.month == now.month &&
                  _month.year == now.year;
              return GestureDetector(
                onTap: () {
                  final selected = DateTime(_month.year, _month.month, day);
                  widget.onSelected(DateFormat('d MMM').format(selected));
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isToday ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: isToday ? Colors.black : Colors.white,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// 5. Legs Picker Sheet
class _LegsPickerSheet extends StatefulWidget {
  final ValueChanged<String> onSelected;
  const _LegsPickerSheet({required this.onSelected});

  @override
  State<_LegsPickerSheet> createState() => _LegsPickerSheetState();
}

class _LegsPickerSheetState extends State<_LegsPickerSheet> {
  double _value = 3;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Legs', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Text('Hour', style: TextStyle(color: Color(0xFFFE8B1E), fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(width: 8),
              const Text('0', style: TextStyle(color: Colors.white, fontSize: 13)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: Colors.white,
                    inactiveTrackColor: Colors.white12,
                    thumbColor: Colors.white,
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _value,
                    min: 0,
                    max: 15,
                    divisions: 15,
                    onChanged: (val) => setState(() => _value = val),
                  ),
                ),
              ),
              const Text('15', style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.onSelected('${_value.round()} hrs');
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2F6FD8)),
                  child: const Text('Submit', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() => _value = 0),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF3B30)),
                  child: const Text('Clear all', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


// 6. Range Slider Sheet (Layover Picker)
class _RangeSliderSheet extends StatefulWidget {
  final String title;
  final ValueChanged<String> onSelected;

  const _RangeSliderSheet({required this.title, required this.onSelected});

  @override
  State<_RangeSliderSheet> createState() => _RangeSliderSheetState();
}

class _RangeSliderSheetState extends State<_RangeSliderSheet> {
  RangeValues _range = const RangeValues(100, 150);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildRow('JED'),
          _buildRow('RUH'),
          _buildRow('DMM'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.onSelected('${_range.start.round()}-${_range.end.round()} hrs');
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2F6FD8)),
                  child: const Text('Submit', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() => _range = const RangeValues(0, 300)),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF3B30)),
                  child: const Text('Clear all', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFFE8B1E), fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(width: 8),
          const Text('0', style: TextStyle(color: Colors.white, fontSize: 13)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white12,
                rangeThumbShape: _TextThumbShape(values: _range),
                trackHeight: 3,
              ),
              child: RangeSlider(
                values: _range,
                min: 0,
                max: 300,
                divisions: 300,
                onChanged: (val) => setState(() => _range = val),
              ),
            ),
          ),
          const Text('300', style: TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }
}

// 7. Time Range Picker Sheet
class _TimeRangeSheet extends StatefulWidget {
  final String title;
  final ValueChanged<String> onSelected;

  const _TimeRangeSheet({required this.title, required this.onSelected});

  @override
  State<_TimeRangeSheet> createState() => _TimeRangeSheetState();
}

class _TimeRangeSheetState extends State<_TimeRangeSheet> {
  RangeValues _range = const RangeValues(10, 18);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildRow('JED'),
          _buildRow('RUH'),
          _buildRow('DMM'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.onSelected('${_range.start.round()}:00 - ${_range.end.round()}:00');
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2F6FD8)),
                  child: const Text('Submit', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() => _range = const RangeValues(0, 23)),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF3B30)),
                  child: const Text('Clear all', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFFE8B1E), fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(width: 8),
          const Text('00:00', style: TextStyle(color: Colors.white, fontSize: 12)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white12,
                rangeThumbShape: _TextThumbShape(values: _range, suffix: ':00'),
                trackHeight: 3,
              ),
              child: RangeSlider(
                values: _range,
                min: 0,
                max: 23,
                divisions: 23,
                onChanged: (val) => setState(() => _range = val),
              ),
            ),
          ),
          const Text('23:00', style: TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

// 8. Wanted/Excluded Selection Sheet
class _WantedExcludedSheet extends StatefulWidget {
  final String title;
  final ValueChanged<String> onSelected;

  const _WantedExcludedSheet({required this.title, required this.onSelected});

  @override
  State<_WantedExcludedSheet> createState() => _WantedExcludedSheetState();
}

class _WantedExcludedSheetState extends State<_WantedExcludedSheet> {
  final List<String> _tags = [
    'Farry Flights', 'Carry over', 'DHD', 'RT',
    'Night flight', 'Stopover', 'Day off',
    'Direct route', 'Reserve'
  ];
  final Set<String> _selectedTags = {};

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const _HeaderTile(label: 'Continent'),
          const _HeaderTile(label: 'Country'),
          const _HeaderTile(label: 'Destination'),

          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              final isSel = _selectedTags.contains(tag);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSel) {
                      _selectedTags.remove(tag);
                    } else {
                      _selectedTags.add(tag);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSel ? const Color(0xFF2F6FD8) : Colors.white10),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      color: isSel ? const Color(0xFF2F6FD8) : Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.onSelected(_selectedTags.isEmpty ? widget.title : _selectedTags.join(', '));
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2F6FD8)),
                  child: const Text('Submit', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() => _selectedTags.clear()),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF3B30)),
                  child: const Text('Clear all', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderTile extends StatelessWidget {
  final String label;
  const _HeaderTile({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const Icon(Icons.keyboard_arrow_down, color: Colors.white54, size: 20),
        ],
      ),
    );
  }
}

// 9. Willing to Fly — day squares matching check_date.png (offline)
class _WillingToFlySheet extends StatefulWidget {
  const _WillingToFlySheet({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  State<_WillingToFlySheet> createState() => _WillingToFlySheetState();
}

class _WillingToFlySheetState extends State<_WillingToFlySheet> {
  final Set<int> _selectedDays = {};
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  int get _daysInMonth => DateUtils.getDaysInMonth(_month.year, _month.month);

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMM').format(_month);

    return Container(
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
                'Select days',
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 16),
                onPressed: () {
                  setState(() {
                    _month = DateTime(_month.year, _month.month - 1);
                    _selectedDays.clear();
                  });
                },
              ),
              Text(
                monthLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                onPressed: () {
                  setState(() {
                    _month = DateTime(_month.year, _month.month + 1);
                    _selectedDays.clear();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: _daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final day = index + 1;
                final isSel = _selectedDays.contains(day);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSel) {
                        _selectedDays.remove(day);
                      } else {
                        _selectedDays.add(day);
                      }
                    });
                  },
                  child: _DaySquareTile(
                    day: day,
                    selected: isSel,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final days = _selectedDays.toList()..sort();
                    final label = days.isEmpty
                        ? ''
                        : '${days.join(', ')} (${DateFormat('MMM').format(_month)})';
                    widget.onSelected(label);
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FD8),
                  ),
                  child: const Text(
                    'Submit',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => setState(() => _selectedDays.clear()),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30),
                  ),
                  child: const Text(
                    'Clear all',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Offline day tile matching `assets/images/ui/check_date.png` design.
class _DaySquareTile extends StatelessWidget {
  const _DaySquareTile({required this.day, required this.selected});

  final int day;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: selected
            ? null
            : Border.all(color: Colors.white38, width: 1),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              '$day',
              style: TextStyle(
                color: selected ? const Color(0xFF2F6FD8) : Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          if (selected)
            Positioned(
              right: 3,
              bottom: 3,
              child: Image.asset(
                'assets/images/ui/checkbox.png',
                width: 12,
                height: 12,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.check,
                  color: Color(0xFF2F6FD8),
                  size: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// 10. Text range thumb painter shape helper
class _TextThumbShape extends RangeSliderThumbShape {
  final RangeValues values;
  final String suffix;

  const _TextThumbShape({required this.values, this.suffix = ''});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(42, 22);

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
    final rect = Rect.fromCenter(center: center, width: 42, height: 22);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(11));
    canvas.drawRRect(rrect, paint);

    final value = thumb == Thumb.start ? values.start : values.end;
    final textSpan = TextSpan(
      style: const TextStyle(
        color: Color(0xFF2F6FD8),
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
      text: '${value.round()}$suffix',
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
