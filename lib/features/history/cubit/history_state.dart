import 'package:equatable/equatable.dart';

import '../data/models/history_model.dart';

class HistoryState extends Equatable {
  const HistoryState({
    this.loading = false,
    this.trips = const [],
    this.airports = const [],
    this.error,
  });

  final bool loading;
  final List<HistoryModel> trips;
  final List<String> airports;
  final String? error;

  HistoryState copyWith({
    bool? loading,
    List<HistoryModel>? trips,
    List<String>? airports,
    String? error,
    bool clearError = false,
  }) {
    return HistoryState(
      loading: loading ?? this.loading,
      trips: trips ?? this.trips,
      airports: airports ?? this.airports,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [loading, trips, airports, error];
}
