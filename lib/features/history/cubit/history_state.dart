import 'package:equatable/equatable.dart';

import '../data/models/history_model.dart';

class HistoryState extends Equatable {
  const HistoryState({this.loading = false, this.trips = const [], this.error});

  final bool loading;
  final List<HistoryModel> trips;
  final String? error;

  HistoryState copyWith({
    bool? loading,
    List<HistoryModel>? trips,
    String? error,
    bool clearError = false,
  }) {
    return HistoryState(
      loading: loading ?? this.loading,
      trips: trips ?? this.trips,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [loading, trips, error];
}
