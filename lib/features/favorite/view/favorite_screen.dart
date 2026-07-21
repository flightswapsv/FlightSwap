import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/figma_background.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../flight/data/repositories/flight_repository.dart';
import '../../flight/view/widgets/trip_details_dialog.dart'
    show showTripDetailsDialogFromFlight;
import '../../flight/view/widgets/flight_card.dart';
import '../../flight/view/widgets/flight_search_bar.dart';
import '../../flight/view/widgets/flight_filter.dart';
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

    return FigmaBackground(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        extendBody: true,
        backgroundColor: Colors.transparent,
        bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.flight),
        body: SafeArea(
            child: AdaptiveBody(
            maxWidth: 860,
            child: Column(
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _showFilter = !_showFilter),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _showFilter ? const Color(0xFF2F6FD8) : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF2F6FD8), width: 1.5),
                      ),
                      child: Icon(
                        Icons.tune,
                        color: _showFilter ? Colors.white : const Color(0xFF2F6FD8),
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FlightSearchBar(
                      controller: _searchController,
                      hintText: context.tr('flightNumber') == 'flightNumber' ? 'Flight number or Card code' : context.tr('flightNumber'),
                      onChanged: (value) {},
                      onSearchPressed: () {
                        FocusScope.of(context).unfocus();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_showFilter) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FlightFilterSection(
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
                        style: const TextStyle(
                          color: Colors.white70,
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
                          child: FlightCard(
                            flight: trip,
                            isDark: isDark,
                            isFavoriteScreen: true,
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
      ),
    );
  }
}
