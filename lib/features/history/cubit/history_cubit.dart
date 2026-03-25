import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/repositories/history_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState());

  final HistoryRepository _repository;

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
