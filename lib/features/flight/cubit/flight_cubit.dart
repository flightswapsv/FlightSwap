import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/models/flight_model.dart';
import '../data/models/publish_trip_request.dart';
import '../data/models/trip_details_model.dart';
import '../data/repositories/flight_repository.dart';
import 'flight_state.dart';

class FlightCubit extends Cubit<FlightState> {
  FlightCubit(this._repository) : super(const FlightState());

  final FlightRepository _repository;

  Future<void> initialize() async {
    emit(state.copyWith(loading: true, error: null, successMessage: null));
    String? firstError;

    Future<List<FlightModel>> safeLoad(
      Future<List<FlightModel>> Function() loader,
    ) async {
      try {
        return await loader();
      } catch (e) {
        firstError ??= errorMessageFrom(e);
        return const <FlightModel>[];
      }
    }

    Future<List<String>> safeLoadAirports() async {
      try {
        return await _repository.getAirports();
      } catch (e) {
        firstError ??= errorMessageFrom(e);
        return const <String>[];
      }
    }

    final results = await Future.wait([
      safeLoad(_repository.getMyFlights),
      safeLoad(_repository.browseFlights),
      safeLoad(_repository.crewFlights),
      safeLoadAirports(),
    ]);

    final allFailed = results.sublist(0, 3).every((item) => (item as List).isEmpty);
    emit(
      state.copyWith(
        loading: false,
        myFlights: results[0] as List<FlightModel>,
        browseFlights: results[1] as List<FlightModel>,
        crewFlights: results[2] as List<FlightModel>,
        airports: results[3] as List<String>,
        error: allFailed ? firstError : null,
      ),
    );
  }

  void selectTab(FlightTab tab) => emit(
    state.copyWith(
      currentTab: tab,
      showComposer: false,
      successMessage: null,
      query: '',
    ),
  );

  void toggleComposer() =>
      emit(state.copyWith(showComposer: !state.showComposer));

  void updateQuery(String query) => emit(state.copyWith(query: query));

  void updateFilters({
    List<String>? filterFlyTypes,
    List<String>? filterLegs,
    String? filterOfferAirport,
    String? filterAskAirport,
    String? filterFromDate,
    String? filterToDate,
  }) {
    emit(state.copyWith(
      filterFlyTypes: filterFlyTypes,
      filterLegs: filterLegs,
      filterOfferAirport: filterOfferAirport,
      filterAskAirport: filterAskAirport,
      filterFromDate: filterFromDate,
      filterToDate: filterToDate,
    ));
  }

  void clearFilters() {
    emit(state.copyWith(
      filterFlyTypes: const [],
      filterLegs: const [],
      filterOfferAirport: '',
      filterAskAirport: '',
      filterFromDate: '',
      filterToDate: '',
    ));
  }

  Future<void> publishFlight(PublishTripRequest request) async {
    emit(state.copyWith(publishing: true, error: null, successMessage: null));
    try {
      await _repository.publishFlight(request);
      emit(
        state.copyWith(
          publishing: false,
          showComposer: false,
          successMessage: 'publishedSuccessfully',
        ),
      );
      await initialize();
    } catch (e) {
      emit(state.copyWith(publishing: false, error: errorMessageFrom(e)));
    }
  }

  Future<TripDetailsModel> getTripDetails(int tripId) {
    return _repository.getTripDetails(tripId);
  }

  Future<String> requestSwap({
    required int publishedTripId,
    required int requesterTripId,
    required String message,
  }) {
    return _repository.requestSwap(
      publishedTripId: publishedTripId,
      requesterTripId: requesterTripId,
      message: message,
    );
  }

  void clearMessages() =>
      emit(state.copyWith(error: null, successMessage: null));
}
