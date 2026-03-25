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
    this.query = '',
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
  final String query;
  final String? error;
  final String? successMessage;

  List<FlightModel> get visibleFlights {
    final source = switch (currentTab) {
      FlightTab.mine => myFlights,
      FlightTab.browse => browseFlights,
      FlightTab.crew => crewFlights,
    };
    if (query.trim().isEmpty) return source;
    return source
        .where(
          (flight) =>
              flight.flightNumber.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  FlightState copyWith({
    bool? loading,
    bool? publishing,
    FlightTab? currentTab,
    bool? showComposer,
    List<FlightModel>? myFlights,
    List<FlightModel>? browseFlights,
    List<FlightModel>? crewFlights,
    String? query,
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
      query: query ?? this.query,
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
    query,
    error,
    successMessage,
  ];
}

const _sentinel = Object();
