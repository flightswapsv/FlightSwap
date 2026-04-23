import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../flight/data/repositories/flight_repository.dart';
import '../data/repositories/history_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository, this._flightRepository)
      : super(const HistoryState());

  final HistoryRepository _repository;
  final FlightRepository _flightRepository;

  Future<void> initialize() async {
    await loadAirports();
  }

  Future<void> loadAirports() async {
    try {
      final airports = await _flightRepository.getAirports();
      emit(state.copyWith(airports: airports));
    } catch (e) {
      // Silently fail for airports - not critical
    }
  }

  Future<void> fetchHistory() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final trips = await _repository.getHistoryTrips();
      emit(state.copyWith(loading: false, trips: trips, clearError: true));
    } catch (e) {
      emit(state.copyWith(loading: false, error: errorMessageFrom(e)));
    }
  }
}
