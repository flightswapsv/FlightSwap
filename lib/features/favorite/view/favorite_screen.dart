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
import '../../flight/data/models/flight_model.dart';
import '../../flight/data/repositories/flight_repository.dart';
import '../../flight/view/widgets/flight_dialogs.dart' show showFlightDateDialog;
import '../../flight/view/widgets/trip_details_dialog.dart'
    show showTripDetailsDialogFromFlight;
import '../../flight/view/widgets/flight_card.dart';
import '../cubit/favorite_cubit.dart';
import '../cubit/favorite_state.dart';
import '../data/repositories/favorite_repository.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FavoriteCubit(
        FavoriteRepository(context.read<AuthRepository>()),
        FlightRepository(context.read<AuthRepository>()),
      )
        ..initialize()
        ..fetchFavorite(),
      child: const _FavoriteView(),
    );
  }
}

class _FavoriteView extends StatefulWidget {
  const _FavoriteView();

  @override
  State<_FavoriteView> createState() => _FavoriteViewState();
}

class _FavoriteViewState extends State<_FavoriteView> {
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
    final isDark = true;
    final titleColor = isDark ? Colors.white : AppColors.primary;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: const Color(0xFF07101E),
      bottomNavigationBar: const AppBottomNavBar(
        currentItem: AppNavItem.favorite,
      ),
      body: SafeArea(
          child: AdaptiveBody(
            maxWidth: 860,
            child: Column(
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _FavoriteSearchField(
                isDark: isDark,
                controller: _searchController,
                onFilterTap: () => setState(() => _showFilter = !_showFilter),
                onSearch: () {
                  // Search action
                },
              ),
            ),
            const SizedBox(height: 16),
            if (_showFilter) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _FavoriteFilterSection(
                  isDark: isDark,
                  airports: context.read<FavoriteCubit>().state.airports,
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
              child: BlocBuilder<FavoriteCubit, FavoriteState>(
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
                        context.read<FavoriteCubit>().fetchFavorite(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: trips.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final trip = trips[index];
                        return GestureDetector(
                          onTap: () => showTripDetailsDialogFromFlight(
                            context,
                            trip,
                            showMessageButton: false,
                          ),
                          child: _FavoriteCard(
                            trip: trip,
                            isDark: isDark,
                          ),
                        );
                      },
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

class _FavoriteSearchField extends StatelessWidget {
  const _FavoriteSearchField({
    required this.isDark,
    required this.controller,
    this.onSearch,
    required this.onFilterTap,
  });
  final bool isDark;
  final TextEditingController controller;
  final VoidCallback? onSearch;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onFilterTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.tune, color: Color(0xFF3B78E7), size: 24),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.6) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF3B78E7).withValues(alpha: 0.5)),
            ),
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF8C8F99), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.primary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Flight number or Card code',
                      hintStyle: const TextStyle(color: Color(0xFF8C8F99), fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: onSearch ?? () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(64, 34),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    context.tr('search') == 'search' ? 'Search' : context.tr('search'),
                    style: const TextStyle(color: Color(0xFF2F6FD8), fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.trip, required this.isDark});

  final FlightModel trip;
  final bool isDark;

  String _normalizeCode(String value, {required String fallback}) {
    final v = value.trim().toUpperCase();
    if (v.isEmpty) return fallback;
    if ({'OFF', 'OFF DAY', 'DAY OFF', 'OFFDAY'}.contains(v)) return 'OFF';
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final localeCode = Localizations.localeOf(context).languageCode;

    final depCode = _normalizeCode(trip.departure, fallback: '---');
    final arrCode = _normalizeCode(trip.arrival, fallback: 'OFF');
    final depDate = _favoriteFormatDate(trip.departureDate ?? trip.date, localeCode);
    final arrDate = _favoriteFormatDate(trip.arrivalDate ?? trip.date, localeCode);

    final reportTime = trip.reportTime?.trim() ?? '';
    final legsLabel = trip.legs != null ? '${trip.legs} legs' : '';
    final flyTypeLabel = trip.flyType?.trim() ?? '';

    bool leftIsMany = depCode.contains('-') || depCode == 'MANY';
    bool rightIsMany = arrCode.contains('-') || arrCode == 'MANY';

    Widget buildFlightInfo() {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            trip.flightNumber.isEmpty ? '--' : trip.flightNumber.toUpperCase(),
            style: const TextStyle(color: Color(0xFF00C4FF), fontWeight: FontWeight.w800, fontSize: AppFonts.s15),
          ),
          const SizedBox(width: 6),
          if (reportTime.isNotEmpty) ...[
            Text(context.tr('reportTimeLabel'), style: TextStyle(color: isDark ? const Color(0xFF8C8F99) : AppColors.primary, fontSize: AppFonts.s10)),
            const SizedBox(width: 4),
            Text(reportTime, style: const TextStyle(color: Color(0xFF00C4FF), fontWeight: FontWeight.w800, fontSize: AppFonts.s11)),
            const SizedBox(width: 6),
          ],
          if (legsLabel.isNotEmpty) ...[
            _FavoriteBadge(label: legsLabel),
            const SizedBox(width: 4),
          ],
          if (flyTypeLabel.isNotEmpty) ...[
            _FavoriteBadge(label: flyTypeLabel),
          ],
        ],
      );
    }

    Widget buildRoute(String code, Color color) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(code, style: TextStyle(color: color, fontSize: AppFonts.s15, fontWeight: FontWeight.w900)),
          const SizedBox(width: 6),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
            alignment: Alignment.center,
            child: const Icon(Icons.add, color: Colors.white, size: 10),
          ),
        ],
      );
    }

    Widget buildLeftHeader() {
      if (leftIsMany && depCode.contains('-')) {
        return buildRoute(depCode, const Color(0xFF00C4FF));
      }
      if (!leftIsMany) {
        return buildFlightInfo();
      }
      return const SizedBox.shrink();
    }

    Widget buildRightHeader() {
      if (rightIsMany && arrCode.contains('-')) {
        return buildRoute(arrCode, const Color(0xFFFF8A1F));
      }
      if (leftIsMany && trip.flightNumber.isNotEmpty && trip.flightNumber.trim() != '--' && trip.flightNumber.trim() != 'MANY') {
        return buildFlightInfo();
      }
      return const SizedBox.shrink();
    }

    Widget buildHeader() {
      final left = buildLeftHeader();
      final right = buildRightHeader();
      final hasLeft = left is! SizedBox;
      final hasRight = right is! SizedBox;
      if (!hasLeft && !hasRight) return const SizedBox.shrink();

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (hasLeft) left,
            if (hasLeft && hasRight) ...[
              const SizedBox(width: 12),
              const Text('|', style: TextStyle(color: Color(0xFFFF8A1F), fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(width: 12),
            ],
            if (hasRight) right,
          ],
        ),
      );
    }

    Widget buildLeftBody() {
      if (leftIsMany) {
        return const Text('Many', style: TextStyle(color: Color(0xFFFF8A1F), fontSize: AppFonts.s24, fontWeight: FontWeight.w900));
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(depCode, style: const TextStyle(color: Color(0xFF00C4FF), fontSize: AppFonts.s26, fontWeight: FontWeight.w900)),
          if (depDate != '--') ...[
            const SizedBox(width: 4),
            Text(depDate, style: const TextStyle(color: Color(0xFF00C4FF), fontSize: AppFonts.s12, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: Color(0xFF00C4FF))),
          ],
        ],
      );
    }

    Widget buildRightBody() {
      if (rightIsMany) {
        return const Text('Many', style: TextStyle(color: Color(0xFFFF8A1F), fontSize: AppFonts.s24, fontWeight: FontWeight.w900));
      }
      if (arrCode == 'OFF' || arrCode == 'DAY OFF') {
        return const Text('Day off', style: TextStyle(color: Color(0xFFFF8A1F), fontSize: AppFonts.s24, fontWeight: FontWeight.w900));
      }
      if (arrCode == 'RESERVE') {
        return const Text('Reserve', style: TextStyle(color: Color(0xFFFF8A1F), fontSize: AppFonts.s24, fontWeight: FontWeight.w900));
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(arrCode, style: const TextStyle(color: Color(0xFF00C4FF), fontSize: AppFonts.s26, fontWeight: FontWeight.w900)),
          if (arrDate != '--') ...[
            const SizedBox(width: 4),
            Text(arrDate, style: const TextStyle(color: Color(0xFF00C4FF), fontSize: AppFonts.s12, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: Color(0xFF00C4FF))),
          ],
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF050B18).withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2F6FD8).withValues(alpha: 0.6), width: 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(child: Center(child: buildLeftBody())),
                Text(
                  context.tr('forLabel').isNotEmpty ? context.tr('forLabel') : 'For',
                  style: const TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.w900, fontSize: AppFonts.s18),
                ),
                Expanded(child: Center(child: buildRightBody())),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.keyboard_arrow_down, color: Colors.white60, size: 24),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share, size: 14, color: Colors.white),
                  label: Text(
                    context.tr('share') == 'share' ? 'Share' : context.tr('share'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8A1F),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: const Size(60, 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.chat_bubble_outline, size: 14, color: Colors.white),
                  label: Text(
                    context.tr('contact') == 'contact' ? 'Contact' : context.tr('contact'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FD8),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: const Size(60, 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 36,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF5350),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.favorite_border, color: Colors.white, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _favoriteFormatDate(String raw, String localeCode) {
  final normalized = raw.trim();
  if (normalized.isEmpty) return '--';
  final parsed = _favoriteTryParseDate(normalized);
  if (parsed == null) return normalized.toUpperCase();
  return DateFormat('d.MMM', localeCode).format(parsed).toUpperCase();
}

DateTime? _favoriteTryParseDate(String raw) {
  if (raw.isEmpty) return null;
  final direct = DateTime.tryParse(raw);
  if (direct != null) return direct;
  for (final pattern in const [
    'd/M/yyyy', 'dd/MM/yyyy', 'd-M-yyyy', 'dd-MM-yyyy',
    'd.M.yyyy', 'dd.MM.yyyy', 'yyyy/M/d', 'yyyy/MM/dd',
    'yyyy-M-d', 'yyyy-MM-dd',
  ]) {
    try { return DateFormat(pattern).parseStrict(raw); } catch (_) {}
  }
  return null;
}

class _FavoriteAirportBlock extends StatelessWidget {
  const _FavoriteAirportBlock({
    required this.code,
    required this.date,
    required this.isDark,
  });
  final String code;
  final String date;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? const Color(0xFF00C4FF) : AppColors.primary;
    return Row(
      children: [
        Text(
          code,
          style: TextStyle(
            color: code == 'OFF' ? const Color(0xFFFF8A1F) : color,
            fontSize: AppFonts.s24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          date,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _FavoriteBadge extends StatelessWidget {
  const _FavoriteBadge({required this.label});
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

class _FavoriteLoSummary extends StatelessWidget {
  const _FavoriteLoSummary({required this.values, required this.valueColor});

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
      final idx = kw == 'محلي' || kw == 'دولي'
          ? s.indexOf(kw)
          : lower.indexOf(kw);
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
      return Wrap(
        spacing: 6,
        runSpacing: 2,
        children: chunks.map(_buildChunk).toList(),
      );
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

class _FavoriteFilterSection extends StatelessWidget {
  const _FavoriteFilterSection({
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
              label: filterOfferAirport.isEmpty ? context.tr('destination') : filterOfferAirport,
              withChevron: true,
              onTap: () async {
                 final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                 final offerOptions = _buildOfferAirportOptions(baseAirports);
                 final res = await _showAirportDialog(
                   context,
                   title: context.tr('offerAirport'),
                   options: offerOptions,
                   initial: filterOfferAirport,
                   alignment: const Alignment(-0.56, 0.06),
                 );
                 if (res != null) onOfferAirportChanged(res);
              },
            ),
            _FieldChip(
              width: 108,
              label: filterAskAirport.isEmpty ? context.tr('destination') : filterAskAirport,
              withChevron: true,
              onTap: () async {
                 final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                 final askOptions = _buildAskAirportOptions(baseAirports);
                 final res = await _showAirportDialog(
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
                Text(context.tr('from'), style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                _FieldChip(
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
                Text(context.tr('to'), style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                _FieldChip(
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
    final isDark = true;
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

List<String> _buildOfferAirportOptions(List<String> base) {
  const fixed = ['JED', 'RUH', 'RT', 'RR', 'OFF'];
  final remaining = base.where((a) => !fixed.contains(a)).toList();
  return [...fixed, ...remaining];
}

List<String> _buildAskAirportOptions(List<String> base) {
  const fixed = ['OFF', 'RT', 'RR', 'JED', 'RUH'];
  final remaining = base.where((a) => !fixed.contains(a)).toList();
  return [...fixed, ...remaining];
}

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
    final isDark = true;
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
                Padding(
                  padding: const EdgeInsets.only(top: 17, left: 18, right: 18, bottom: 17),
                  child: Container(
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
    final isDark = true;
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
    final isDark = true;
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
