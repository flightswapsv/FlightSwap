import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../flight/data/repositories/flight_repository.dart';
import '../data/repositories/favorite_repository.dart';
import 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  FavoriteCubit(this._repository, this._flightRepository)
      : super(const FavoriteState());

  final FavoriteRepository _repository;
  final FlightRepository _flightRepository;

  Future<void> initialize() async {
    await loadAirports();
  }

  Future<void> loadAirports() async {
    try {
      final airports = await _flightRepository.getAirports();
      emit(state.copyWith(airports: airports));
    } catch (e) {

    }
  }

  Future<void> fetchFavorite() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final trips = await _repository.getFavoriteTrips();
      emit(state.copyWith(loading: false, trips: trips, clearError: true));
    } catch (e) {
      emit(state.copyWith(loading: false, error: errorMessageFrom(e)));
    }
  }
}
