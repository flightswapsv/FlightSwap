import 'package:equatable/equatable.dart';

import '../../flight/data/models/flight_model.dart';

class FavoriteState extends Equatable {
  const FavoriteState({
    this.loading = false,
    this.trips = const [],
    this.airports = const [],
    this.error,
  });

  final bool loading;
  final List<FlightModel> trips;
  final List<String> airports;
  final String? error;

  FavoriteState copyWith({
    bool? loading,
    List<FlightModel>? trips,
    List<String>? airports,
    String? error,
    bool clearError = false,
  }) {
    return FavoriteState(
      loading: loading ?? this.loading,
      trips: trips ?? this.trips,
      airports: airports ?? this.airports,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [loading, trips, airports, error];
}
