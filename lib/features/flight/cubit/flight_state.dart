import 'package:equatable/equatable.dart';

import '../data/models/flight_model.dart';

enum FlightTab { mine, browse, crew }

class FlightState extends Equatable {
  const FlightState({
    this.loading = false,
    this.publishing = false,
    this.currentTab = FlightTab.mine,
    this.showComposer = false,
    this.myFlights = const [],
    this.browseFlights = const [],
    this.crewFlights = const [],
    this.airports = const [],
    this.query = '',
    this.filterFlyTypes = const [],
    this.filterLegs = const [],
    this.filterOfferAirport = '',
    this.filterAskAirport = '',
    this.filterFromDate = '',
    this.filterToDate = '',
    this.error,
    this.successMessage,
  });

  final bool loading;
  final bool publishing;
  final FlightTab currentTab;
  final bool showComposer;
  final List<FlightModel> myFlights;
  final List<FlightModel> browseFlights;
  final List<FlightModel> crewFlights;
  final List<String> airports;
  final String query;
  final List<String> filterFlyTypes;
  final List<String> filterLegs;
  final String filterOfferAirport;
  final String filterAskAirport;
  final String filterFromDate;
  final String filterToDate;
  final String? error;
  final String? successMessage;

  List<FlightModel> get visibleFlights {
    final source = switch (currentTab) {
      FlightTab.mine => myFlights,
      FlightTab.browse => browseFlights,
      FlightTab.crew => crewFlights,
    };
    if (query.trim().isEmpty &&
        filterFlyTypes.isEmpty &&
        filterLegs.isEmpty &&
        filterOfferAirport.isEmpty &&
        filterAskAirport.isEmpty &&
        filterFromDate.isEmpty &&
        filterToDate.isEmpty) {
      return source;
    }

    final normalized = query.toLowerCase();

    return source.where((flight) {
      if (normalized.isNotEmpty) {
        final matchesQuery = flight.flightNumber.toLowerCase().contains(normalized) ||
            flight.departure.toLowerCase().contains(normalized) ||
            flight.arrival.toLowerCase().contains(normalized) ||
            flight.date.toLowerCase().contains(normalized);
        if (!matchesQuery) return false;
      }

      if (filterFlyTypes.isNotEmpty) {
        if (!filterFlyTypes.contains(flight.displayFlyType)) return false;
      }

      if (filterLegs.isNotEmpty) {
        if (!filterLegs.contains(flight.legs?.toString() ?? '10')) return false;
      }

      if (filterOfferAirport.isNotEmpty && filterOfferAirport != 'AIR PORT' && filterOfferAirport != 'المطار') {
        if (flight.departureCode != filterOfferAirport) return false;
      }

      if (filterAskAirport.isNotEmpty && filterAskAirport != 'AIR PORT' && filterAskAirport != 'المطار') {
        if (flight.arrivalCode != filterAskAirport) return false;
      }

      if (filterFromDate.isNotEmpty && filterFromDate != 'Date' && filterFromDate != 'التاريخ') {
        // assume format YYYY-MM-DD or comparable
        if (flight.date.compareTo(filterFromDate) < 0) return false;
      }

      if (filterToDate.isNotEmpty && filterToDate != 'Date' && filterToDate != 'التاريخ') {
        if (flight.date.compareTo(filterToDate) > 0) return false;
      }

      return true;
    }).toList();
  }

  FlightState copyWith({
    bool? loading,
    bool? publishing,
    FlightTab? currentTab,
    bool? showComposer,
    List<FlightModel>? myFlights,
    List<FlightModel>? browseFlights,
    List<FlightModel>? crewFlights,
    List<String>? airports,
    String? query,
    List<String>? filterFlyTypes,
    List<String>? filterLegs,
    String? filterOfferAirport,
    String? filterAskAirport,
    String? filterFromDate,
    String? filterToDate,
    Object? error = _sentinel,
    Object? successMessage = _sentinel,
  }) {
    return FlightState(
      loading: loading ?? this.loading,
      publishing: publishing ?? this.publishing,
      currentTab: currentTab ?? this.currentTab,
      showComposer: showComposer ?? this.showComposer,
      myFlights: myFlights ?? this.myFlights,
      browseFlights: browseFlights ?? this.browseFlights,
      crewFlights: crewFlights ?? this.crewFlights,
      airports: airports ?? this.airports,
      query: query ?? this.query,
      filterFlyTypes: filterFlyTypes ?? this.filterFlyTypes,
      filterLegs: filterLegs ?? this.filterLegs,
      filterOfferAirport: filterOfferAirport ?? this.filterOfferAirport,
      filterAskAirport: filterAskAirport ?? this.filterAskAirport,
      filterFromDate: filterFromDate ?? this.filterFromDate,
      filterToDate: filterToDate ?? this.filterToDate,
      error: error == _sentinel ? this.error : error as String?,
      successMessage: successMessage == _sentinel
          ? this.successMessage
          : successMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    publishing,
    currentTab,
    showComposer,
    myFlights,
    browseFlights,
    crewFlights,
    airports,
    query,
    filterFlyTypes,
    filterLegs,
    filterOfferAirport,
    filterAskAirport,
    filterFromDate,
    filterToDate,
    error,
    successMessage,
  ];
}

const _sentinel = Object();
