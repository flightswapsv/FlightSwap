import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../flight/data/repositories/flight_repository.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../data/models/history_model.dart';
import '../data/repositories/history_repository.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryCubit(
        HistoryRepository(context.read<AuthRepository>()),
        FlightRepository(context.read<AuthRepository>()),
      )
        ..initialize()
        ..fetchHistory(),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  bool _showFilter = false;
  List<String> _filterFlyTypes = [];
  List<String> _filterLegs = [];
  String _filterOfferAirport = '';
  String _filterAskAirport = '';
  String _filterFromDate = '';
  String _filterToDate = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : AppColors.primary;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF3F3F3),
      bottomNavigationBar: const AppBottomNavBar(
        currentItem: AppNavItem.history,
      ),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 860,
          child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              context.tr('history'),
              style: TextStyle(
                color: titleColor,
                fontSize: AppFonts.s18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _HistorySearchField(
                controller: _searchController,
                onFilterTap: () => setState(() => _showFilter = !_showFilter),
              ),
            ),
            const SizedBox(height: 16),
            if (_showFilter) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _HistoryFilterSection(
                  isDark: isDark,
                  airports: context.read<HistoryCubit>().state.airports,
                  filterFlyTypes: _filterFlyTypes,
                  filterLegs: _filterLegs,
                  filterOfferAirport: _filterOfferAirport,
                  filterAskAirport: _filterAskAirport,
                  filterFromDate: _filterFromDate,
                  filterToDate: _filterToDate,
                  onFlyTypesChanged: (val) => setState(() => _filterFlyTypes = val),
                  onLegsChanged: (val) => setState(() => _filterLegs = val),
                  onOfferAirportChanged: (val) => setState(() => _filterOfferAirport = val),
                  onAskAirportChanged: (val) => setState(() => _filterAskAirport = val),
                  onFromDateChanged: (val) => setState(() => _filterFromDate = val),
                  onToDateChanged: (val) => setState(() => _filterToDate = val),
                  onSubmit: () => setState(() => _showFilter = false),
                  onClear: () {
                    setState(() {
                      _filterFlyTypes.clear();
                      _filterLegs.clear();
                      _filterOfferAirport = '';
                      _filterAskAirport = '';
                      _filterFromDate = '';
                      _filterToDate = '';
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 18),
            Expanded(
              child: BlocBuilder<HistoryCubit, HistoryState>(
                builder: (context, state) {
                  if (state.loading && state.trips.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final trips = state.trips.where((trip) {
                    if (_query.isNotEmpty) {
                      final matches = trip.flightNumber.toLowerCase().contains(_query) ||
                          trip.departure.toLowerCase().contains(_query) ||
                          trip.arrival.toLowerCase().contains(_query) ||
                          trip.date.toLowerCase().contains(_query);
                      if (!matches) return false;
                    }

                    if (_filterFlyTypes.isNotEmpty) {
                      if (!_filterFlyTypes.contains(trip.flyType)) return false;
                    }

                    if (_filterLegs.isNotEmpty) {
                      if (!_filterLegs.contains(trip.legs?.toString() ?? '10')) return false;
                    }

                    if (_filterOfferAirport.isNotEmpty && _filterOfferAirport != 'AIR PORT' && _filterOfferAirport != 'المطار') {
                      if (trip.departure.toUpperCase() != _filterOfferAirport) return false;
                    }

                    if (_filterAskAirport.isNotEmpty && _filterAskAirport != 'AIR PORT' && _filterAskAirport != 'المطار') {
                      if (trip.arrival.toUpperCase() != _filterAskAirport) return false;
                    }

                    if (_filterFromDate.isNotEmpty && _filterFromDate != 'Date' && _filterFromDate != 'التاريخ') {
                      if (trip.date.compareTo(_filterFromDate) < 0) return false;
                    }

                    if (_filterToDate.isNotEmpty && _filterToDate != 'Date' && _filterToDate != 'التاريخ') {
                      if (trip.date.compareTo(_filterToDate) > 0) return false;
                    }

                    return true;
                  }).toList();

                  if (trips.isEmpty) {
                    return Center(
                      child: Text(
                        state.error ?? context.tr('noTripsFound'),
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<HistoryCubit>().fetchHistory(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: trips.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          _HistoryCard(trip: trips[index], isDark: isDark),
                    ),
                  );
                },
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _HistorySearchField extends StatelessWidget {
  const _HistorySearchField({required this.controller, this.onFilterTap});

  final TextEditingController controller;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 31,
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : const Color(0xFF434343),
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1B2030)
              : const Color(0xFFE8EBF1),
          hintText: context.tr('flightNumber'),
          hintStyle: const TextStyle(color: Color(0xFF8C8F99), fontSize: AppFonts.s15),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 36,
            maxWidth: 36,
            minHeight: 31,
            maxHeight: 31,
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 36,
            maxWidth: 36,
            minHeight: 31,
            maxHeight: 31,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 4, right: 2),
            child: Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: 24,
                height: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFF3B78E7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.search, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
          suffixIcon: GestureDetector(
            onTap: onFilterTap,
            child: const Padding(
              padding: EdgeInsets.only(right: 4, left: 2),
              child: Align(
                alignment: Alignment.center,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF3B78E7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.tune, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF9AA7BE)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF9AA7BE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF3B78E7)),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.trip, required this.isDark});

  final HistoryModel trip;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final primaryBlue = const Color(0xFF10B7FF);
    final labelBlue = const Color(0xFF2F6FD8);
    final orange = const Color(0xFFFF972D);
    final yellow = const Color(0xFFFFC400);
    final whiteOrGrey = isDark ? Colors.white : const Color(0xFF8A8F9E);
    final border = const Color(0xFF2F6FD8);
    final localeCode = Localizations.localeOf(context).languageCode;

    final parsed = DateTime.tryParse(trip.date);
    final monthText = parsed == null
        ? (localeCode == 'ar' ? '1.مار' : '1.MAR')
        : DateFormat('d.MMM', localeCode).format(parsed).toUpperCase();
    final reportTime = parsed == null ? '19:50' : _reportTime(parsed);
    final loTime = parsed == null ? '19:00' : _loTime(parsed);
    final departure = trip.departure.trim().isEmpty
        ? 'RUH'
        : trip.departure.toUpperCase();
    final arrival = trip.arrival.trim().isEmpty
        ? 'OFF'
        : trip.arrival.toUpperCase();
    final tagTexts = <String>[
      _legsTagLabel(context),
      ..._flyTypeTags(trip.flyType),
    ];
    final offerLoValues = _parseLoValues(trip.lo, fallback: loTime);
    final askLoValue = arrival == 'OFF'
        ? context.tr('none')
        : (offerLoValues.isNotEmpty ? offerLoValues.first : loTime);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.6),
        color: Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                trip.flightNumber.isEmpty
                    ? '--'
                    : trip.flightNumber.toUpperCase(),
                style: TextStyle(
                  color: whiteOrGrey,
                  fontSize: AppFonts.s17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                context.tr('reportTimeLabel'),
                style: TextStyle(
                  color: labelBlue,
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                reportTime,
                style: TextStyle(
                  color: labelBlue,
                  fontSize: AppFonts.s16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: tagTexts.map((text) => _Tag(text: text)).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          departure,
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: AppFonts.s34 / 2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          monthText,
                          style: const TextStyle(
                            color: Color(0xFF14B0FF),
                            fontSize: AppFonts.s27 / 2,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF14B0FF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          context.tr('lo'),
                          style: TextStyle(color: labelBlue, fontSize: AppFonts.s30 / 2),
                        ),
                        ...offerLoValues
                            .map(
                              (value) => Text(
                                value,
                                style: TextStyle(
                                  color: yellow,
                                  fontSize: AppFonts.s30 / 2,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.tr('forLabel'),
                  style: TextStyle(
                    color: orange,
                    fontSize: AppFonts.s30 / 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          arrival,
                          style: TextStyle(
                            color: arrival == 'OFF' ? orange : primaryBlue,
                            fontSize: AppFonts.s34 / 2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          monthText,
                          style: const TextStyle(
                            color: Color(0xFF14B0FF),
                            fontSize: AppFonts.s27 / 2,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF14B0FF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          context.tr('lo'),
                          style: TextStyle(color: labelBlue, fontSize: AppFonts.s30 / 2),
                        ),
                        Text(
                          askLoValue,
                          style: TextStyle(
                            color: arrival == 'OFF' ? orange : Colors.redAccent,
                            fontSize: AppFonts.s30 / 2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _reportTime(DateTime date) {
    final h = date.hour == 0 ? 19 : date.hour;
    final m = date.minute == 0 ? 50 : date.minute;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String _loTime(DateTime date) {
    final h = date.hour == 0 ? 19 : date.hour;
    final m = date.minute == 0 ? 0 : date.minute;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String _legsTagLabel(BuildContext context) {
    final legs = trip.legs;
    if (legs == 4) return context.tr('legsOption4');
    if (legs == 8) return context.tr('legsOption8');
    if (legs == 10) return context.tr('legsOption10');
    if (legs != null && legs > 0) return '$legs ${context.tr('legs')}';
    return context.tr('legsOption10');
  }

  List<String> _flyTypeTags(String? rawFlyType) {
    final fallback = <String>['TVL', 'CO'];
    final raw = rawFlyType?.trim() ?? '';
    if (raw.isEmpty) return fallback;

    final tokens = raw
        .split(RegExp(r'[\s,;/|]+'))
        .map((item) => item.trim().toUpperCase())
        .where((item) => item.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return fallback;

    final unique = <String>{};
    final normalized = <String>[];
    for (final token in tokens) {
      if (token.length > 6) continue;
      if (unique.add(token)) normalized.add(token);
    }
    return normalized.isEmpty ? fallback : normalized.take(2).toList();
  }

  List<String> _parseLoValues(String? rawLo, {required String fallback}) {
    final raw = rawLo?.trim() ?? '';
    if (raw.isEmpty) return <String>[fallback, fallback, fallback];

    final matchTimes = RegExp(r'\b\d{1,2}:\d{2}\b')
        .allMatches(raw)
        .map((match) => match.group(0))
        .whereType<String>()
        .toList();
    if (matchTimes.isNotEmpty) return matchTimes;

    final parts = raw
        .split(RegExp(r'[,;\n|]+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    return parts.isEmpty ? <String>[fallback] : parts;
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF3E3200),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFC400)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFC400),
          fontSize: AppFonts.s11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _HistoryFilterSection extends StatelessWidget {
  const _HistoryFilterSection({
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
             _FieldChip(
                width: 120,
                label: filterFlyTypes.isEmpty ? context.tr('flyType') : filterFlyTypes.join(','),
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
             _FieldChip(
                width: 120,
                label: filterLegs.isEmpty ? context.tr('legs') : filterLegs.first,
                withChevron: true,
                onTap: () async {
                   final initial = filterLegs.isEmpty ? 6 : (int.tryParse(filterLegs.first) ?? 6);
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
            _ActionPill(context.tr('offer')),
            _ActionPill(context.tr('ask')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 108,
              label: filterOfferAirport.isEmpty ? context.tr('airport') : filterOfferAirport,
              withChevron: true,
              onTap: () async {
                 final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                 final offerOptions = ['OFF', ...baseAirports];
                 final res = await _showAirportDialog(
                   context,
                   title: context.tr('airport'),
                   options: offerOptions,
                   initial: filterOfferAirport,
                   alignment: const Alignment(-0.56, 0.06),
                 );
                 if (res != null) onOfferAirportChanged(res);
              },
            ),
            _FieldChip(
              width: 108,
              label: filterAskAirport.isEmpty ? context.tr('airport') : filterAskAirport,
              withChevron: true,
              onTap: () async {
                 final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                 final askOptions = ['OFF', ...baseAirports];
                 final res = await _showAirportDialog(
                   context,
                   title: context.tr('airport'),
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
                Text(context.tr('from'), style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                _FieldChip(
                  width: 90,
                  label: filterFromDate.isEmpty ? context.tr('date') : filterFromDate,
                  leading: Icons.calendar_month_outlined,
                  onTap: () async {
                     final val = await _showDateDialog(context, initial: filterFromDate);
                     if (val != null) onFromDateChanged(val);
                  },
                ),
              ],
            ),
            Row(
              children: [
                Text(context.tr('to'), style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                _FieldChip(
                  width: 90,
                  label: filterToDate.isEmpty ? context.tr('date') : filterToDate,
                  leading: Icons.calendar_month_outlined,
                  onTap: () async {
                     final val = await _showDateDialog(context, initial: filterToDate);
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
                side: BorderSide(color: isDark ? Colors.white : AppColors.primary, width: 1.2),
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
                side: BorderSide(color: isDark ? Colors.white : const Color(0xFFFF3B45), width: 1.2),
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

class _FieldChip extends StatelessWidget {
  const _FieldChip({
    this.width = 96,
    required this.label,
    this.onTap,
    this.withChevron = false,
    this.leading,
  });
  final double width;
  final String label;
  final VoidCallback? onTap;
  final bool withChevron;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
              Icon(
                leading,
                size: 18,
                color: isDark ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark
                      ? (label == 'OFF' || label == 'OFF'
                            ? const Color(0xFFFF8A1F)
                            : Colors.white)
                      : AppColors.primary,
                  fontSize: AppFonts.s13,
                ),
              ),
            ),
            if (withChevron)
              Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: isDark ? Colors.white : AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill(this.label);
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

// Dialogs and Helpers
Future<String?> _showAirportDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  String initial = '',
  Alignment alignment = const Alignment(0, -0.08),
}) async {
  final initialAirport = _resolveInitialAirportOption(options, initial);

  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _AirportPickerDialog(
      title: title,
      options: options,
      initialAirport: initialAirport,
      alignment: alignment,
    ),
  );
}

String _resolveInitialAirportOption(List<String> options, String initial) {
  final text = initial.trim().toUpperCase();
  if (text.isEmpty) return options.first;

  final matched = options.firstWhere(
    (option) => option.toUpperCase() == text,
    orElse: () => '',
  );
  if (matched.isNotEmpty) return matched;

  return options.first;
}

Color _flightPopupScrimColor(bool isDark) {
  return isDark
      ? Colors.black.withValues(alpha: 0.34)
      : Colors.white.withValues(alpha: 0.62);
}

ImageFilter _flightPopupBlur() {
  return ImageFilter.blur(sigmaX: 100, sigmaY: 100);
  // return ImageFilter.blur(sigmaX: 4.6, sigmaY: 4.6);
}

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
      _filteredOptions = widget.options.take(5).toList();
    } else {
      _filteredOptions = widget.options
          .where((option) => option.toLowerCase().contains(query))
          .take(5)
          .toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final panelColor = Colors.transparent;
    final optionsPanel = isDark
        ? const Color(0xFF2B65C9)
        : const Color(0xFF2F6FD8);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 122,
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: primaryOrWhite,
                      width: 1.2,
                    ),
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
                            hintText: context.tr('search'),
                            hintStyle: TextStyle(
                              fontSize: 10,
                              color: isDark ? Colors.white38 : Colors.grey,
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
                              .map(
                                (option) => InkWell(
                                  onTap: () =>
                                      setState(() => _selectedAirport = option),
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
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                            color: Colors.transparent,
                                          ),
                                          child: _selectedAirport == option
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 12,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 33,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, _selectedAirport),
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
                Positioned(
                  top: -17,
                  left: -18,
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
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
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

Future<String?> _showDateDialog(
  BuildContext context, {
  String initial = '',
}) async {
  final now = DateTime.now();
  final parsedInitial = DateTime.tryParse(initial);
  final firstDate = DateTime(now.year - 1, 1, 1);
  final lastDate = DateTime(now.year + 2, 12, 31);

  final initialDate =
      parsedInitial != null &&
          !parsedInitial.isBefore(firstDate) &&
          !parsedInitial.isAfter(lastDate)
      ? parsedInitial
      : now;

  final picked = await showDialog<DateTime>(
    context: context,
    barrierDismissible: true,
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
  State<_FlightDatePickerDialog> createState() =>
      _FlightDatePickerDialogState();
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
    final firstWeekday = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    ).weekday;
    return firstWeekday % 7;
  }

  bool get _canGoPrevious {
    final previousMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    final firstOfVisible = DateTime(previousMonth.year, previousMonth.month, 1);
    return !firstOfVisible.isBefore(DateTime(widget.firstDate.year, widget.firstDate.month, 1));
  }

  bool get _canGoNext {
    final nextMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    final firstOfNext = DateTime(nextMonth.year, nextMonth.month, 1);
    return !firstOfNext.isAfter(DateTime(widget.lastDate.year, widget.lastDate.month, 1));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final dayNames = <String>['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Center(
            child: Container(
              width: 280,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151A22) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryOrWhite, width: 1.5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: _canGoPrevious
                            ? () => setState(() {
                                  _visibleMonth = DateTime(
                                    _visibleMonth.year,
                                    _visibleMonth.month - 1,
                                  );
                                })
                            : null,
                        icon: Icon(
                          Icons.chevron_left,
                          color: _canGoPrevious ? primaryOrWhite : Colors.grey,
                        ),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_visibleMonth),
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: _canGoNext
                            ? () => setState(() {
                                  _visibleMonth = DateTime(
                                    _visibleMonth.year,
                                    _visibleMonth.month + 1,
                                  );
                                })
                            : null,
                        icon: Icon(
                          Icons.chevron_right,
                          color: _canGoNext ? primaryOrWhite : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 7,
                    children: dayNames
                        .map(
                          (n) => Center(
                            child: Text(
                              n,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                    ),
                    itemCount: _daysInMonth + _leadingEmptyCells,
                    itemBuilder: (context, index) {
                      if (index < _leadingEmptyCells) {
                        return const SizedBox.shrink();
                      }
                      final day = index - _leadingEmptyCells + 1;
                      final date = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month,
                        day,
                      );
                      final isSelected = _selectedDate != null &&
                          _selectedDate!.year == date.year &&
                          _selectedDate!.month == date.month &&
                          _selectedDate!.day == date.day;
                      final isToday = DateTime.now().year == date.year &&
                          DateTime.now().month == date.month &&
                          DateTime.now().day == date.day;
                      final isOutOfRange = date.isBefore(widget.firstDate) ||
                          date.isAfter(widget.lastDate);

                      return GestureDetector(
                        onTap: isOutOfRange
                            ? null
                            : () => setState(() => _selectedDate = date),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : null,
                            shape: BoxShape.circle,
                            border: isToday
                                ? Border.all(color: AppColors.primary)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              day.toString(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isOutOfRange
                                    ? Colors.grey
                                    : (isSelected
                                        ? Colors.white
                                        : (isDark ? Colors.white : Colors.black)),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          context.tr('cancel'),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _selectedDate == null
                            ? null
                            : () => Navigator.pop(context, _selectedDate),
                        child: Text(
                          context.tr('ok'),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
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
                Positioned(
                  top: -17,
                  left: -18,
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
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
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
    final orange = const Color(0xFFFF8A1F);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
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
                            Text('0', style: TextStyle(color: orange, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Text('10', style: TextStyle(color: orange, fontWeight: FontWeight.bold)),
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
                            side: BorderSide(color: isDark ? Colors.white : AppColors.primary, width: 1.2),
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
                Positioned(
                  top: -17,
                  left: -18,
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
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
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
    final Canvas canvas = context.canvas;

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
