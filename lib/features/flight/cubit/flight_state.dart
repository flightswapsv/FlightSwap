import 'package:equatable/equatable.dart';

import '../data/models/flight_model.dart';

enum FlightTab { roster, mine, browse, saved }

class FlightState extends Equatable {
  const FlightState({
    this.loading = false,
    this.loadingMore = false,
    this.publishing = false,
    this.currentTab = FlightTab.mine,
    this.showComposer = false,
    this.myFlights = const [],
    this.browseFlights = const [],
    this.rosterFlights = const [],
    this.savedFlights = const [],
    this.airports = const [],
    this.query = '',
    this.filterFlyTypes = const [],
    this.filterLegs = const [],
    this.filterOfferAirport = '',
    this.filterAskAirport = '',
    this.filterFromDate = '',
    this.filterToDate = '',

    this.myPage = 1,
    this.myLastPage = 1,
    this.browsePage = 1,
    this.browseLastPage = 1,
    this.rosterPage = 1,
    this.rosterLastPage = 1,
    this.savedPage = 1,
    this.savedLastPage = 1,
    this.error,
    this.successMessage,
  });

  final bool loading;
  final bool loadingMore;
  final bool publishing;
  final FlightTab currentTab;
  final bool showComposer;
  final List<FlightModel> myFlights;
  final List<FlightModel> browseFlights;
  final List<FlightModel> rosterFlights;
  final List<FlightModel> savedFlights;
  final List<String> airports;
  final String query;
  final List<String> filterFlyTypes;
  final List<String> filterLegs;
  final String filterOfferAirport;
  final String filterAskAirport;
  final String filterFromDate;
  final String filterToDate;
  final int myPage;
  final int myLastPage;
  final int browsePage;
  final int browseLastPage;
  final int rosterPage;
  final int rosterLastPage;
  final int savedPage;
  final int savedLastPage;
  final String? error;
  final String? successMessage;

  bool get hasMore {
    return switch (currentTab) {
      FlightTab.mine => myPage < myLastPage,
      FlightTab.browse => browsePage < browseLastPage,
      FlightTab.roster => rosterPage < rosterLastPage,
      FlightTab.saved => savedPage < savedLastPage,
    };
  }

  int get currentPage => switch (currentTab) {
    FlightTab.mine => myPage,
    FlightTab.browse => browsePage,
    FlightTab.roster => rosterPage,
    FlightTab.saved => savedPage,
  };

  List<FlightModel> get visibleFlights {
    final source = switch (currentTab) {
      FlightTab.mine => myFlights,
      FlightTab.browse => browseFlights,
      FlightTab.roster => rosterFlights,
      FlightTab.saved => savedFlights,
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
        final matchesQuery =
            flight.displayCardId.toLowerCase().contains(normalized) ||
            flight.flightNumber.toLowerCase().contains(normalized) ||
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

      if (filterOfferAirport.isNotEmpty &&
          filterOfferAirport != 'AIR PORT' &&
          filterOfferAirport != 'المطار') {
        if (flight.departureCode != filterOfferAirport) return false;
      }

      if (filterAskAirport.isNotEmpty &&
          filterAskAirport != 'AIR PORT' &&
          filterAskAirport != 'المطار') {
        if (flight.arrivalCode != filterAskAirport) return false;
      }

      if (filterFromDate.isNotEmpty &&
          filterFromDate != 'Date' &&
          filterFromDate != 'التاريخ') {
        if (flight.date.compareTo(filterFromDate) < 0) return false;
      }

      if (filterToDate.isNotEmpty &&
          filterToDate != 'Date' &&
          filterToDate != 'التاريخ') {
        if (flight.date.compareTo(filterToDate) > 0) return false;
      }

      return true;
    }).toList();
  }

  FlightState copyWith({
    bool? loading,
    bool? loadingMore,
    bool? publishing,
    FlightTab? currentTab,
    bool? showComposer,
    List<FlightModel>? myFlights,
    List<FlightModel>? browseFlights,
    List<FlightModel>? rosterFlights,
    List<FlightModel>? savedFlights,
    List<String>? airports,
    String? query,
    List<String>? filterFlyTypes,
    List<String>? filterLegs,
    String? filterOfferAirport,
    String? filterAskAirport,
    String? filterFromDate,
    String? filterToDate,
    int? myPage,
    int? myLastPage,
    int? browsePage,
    int? browseLastPage,
    int? rosterPage,
    int? rosterLastPage,
    int? savedPage,
    int? savedLastPage,
    Object? error = _sentinel,
    Object? successMessage = _sentinel,
  }) {
    return FlightState(
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      publishing: publishing ?? this.publishing,
      currentTab: currentTab ?? this.currentTab,
      showComposer: showComposer ?? this.showComposer,
      myFlights: myFlights ?? this.myFlights,
      browseFlights: browseFlights ?? this.browseFlights,
      rosterFlights: rosterFlights ?? this.rosterFlights,
      savedFlights: savedFlights ?? this.savedFlights,
      airports: airports ?? this.airports,
      query: query ?? this.query,
      filterFlyTypes: filterFlyTypes ?? this.filterFlyTypes,
      filterLegs: filterLegs ?? this.filterLegs,
      filterOfferAirport: filterOfferAirport ?? this.filterOfferAirport,
      filterAskAirport: filterAskAirport ?? this.filterAskAirport,
      filterFromDate: filterFromDate ?? this.filterFromDate,
      filterToDate: filterToDate ?? this.filterToDate,
      myPage: myPage ?? this.myPage,
      myLastPage: myLastPage ?? this.myLastPage,
      browsePage: browsePage ?? this.browsePage,
      browseLastPage: browseLastPage ?? this.browseLastPage,
      rosterPage: rosterPage ?? this.rosterPage,
      rosterLastPage: rosterLastPage ?? this.rosterLastPage,
      savedPage: savedPage ?? this.savedPage,
      savedLastPage: savedLastPage ?? this.savedLastPage,
      error: error == _sentinel ? this.error : error as String?,
      successMessage: successMessage == _sentinel
          ? this.successMessage
          : successMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    loadingMore,
    publishing,
    currentTab,
    showComposer,
    myFlights,
    browseFlights,
    rosterFlights,
    savedFlights,
    airports,
    query,
    filterFlyTypes,
    filterLegs,
    filterOfferAirport,
    filterAskAirport,
    filterFromDate,
    filterToDate,
    myPage,
    myLastPage,
    browsePage,
    browseLastPage,
    rosterPage,
    rosterLastPage,
    savedPage,
    savedLastPage,
    error,
    successMessage,
  ];
}

const _sentinel = Object();
