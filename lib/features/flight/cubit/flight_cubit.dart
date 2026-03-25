import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/models/publish_trip_request.dart';
import '../data/repositories/flight_repository.dart';
import 'flight_state.dart';

class FlightCubit extends Cubit<FlightState> {
  FlightCubit(this._repository) : super(const FlightState());

  final FlightRepository _repository;

  Future<void> initialize() async {
    emit(state.copyWith(loading: true, error: null, successMessage: null));
    try {
      final results = await Future.wait([
        _repository.getMyFlights(),
        _repository.browseFlights(),
        _repository.crewFlights(),
      ]);
      emit(
        state.copyWith(
          loading: false,
          myFlights: results[0],
          browseFlights: results[1],
          crewFlights: results[2],
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: errorMessageFrom(e)));
    }
  }

  void selectTab(FlightTab tab) => emit(
    state.copyWith(currentTab: tab, showComposer: false, successMessage: null),
  );

  void toggleComposer() =>
      emit(state.copyWith(showComposer: !state.showComposer));

  void updateQuery(String query) => emit(state.copyWith(query: query));

  Future<void> publishFlight(PublishTripRequest request) async {
    emit(state.copyWith(publishing: true, error: null, successMessage: null));
    try {
      await _repository.publishFlight(request);
      emit(
        state.copyWith(
          publishing: false,
          showComposer: false,
          successMessage: 'Published successfully',
        ),
      );
      await initialize();
    } catch (e) {
      emit(state.copyWith(publishing: false, error: errorMessageFrom(e)));
    }
  }

  void clearMessages() =>
      emit(state.copyWith(error: null, successMessage: null));
}
