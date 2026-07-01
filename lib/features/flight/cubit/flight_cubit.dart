import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/models/flight_model.dart';
import '../data/models/publish_trip_request.dart';
import '../data/models/trip_details_model.dart';
import '../data/repositories/flight_repository.dart'
    show FlightPage, FlightRepository;
import 'flight_state.dart';

class FlightCubit extends Cubit<FlightState> {
  FlightCubit(this._repository) : super(const FlightState());

  final FlightRepository _repository;

  Future<void> initialize({bool isRefresh = false}) async {
    // Only show full loading if not a pull-to-refresh or if lists are empty
    final showFullLoading = !isRefresh && 
        state.myFlights.isEmpty && 
        state.browseFlights.isEmpty && 
        state.crewFlights.isEmpty;

    emit(
      state.copyWith(
        loading: showFullLoading,
        error: null,
        successMessage: null,
      ),
    );

    String? firstError;

    Future<FlightPage> safeLoad(
      Future<FlightPage> Function({int page}) loader,
    ) async {
      try {
        return await loader(page: 1);
      } catch (e) {
        firstError ??= errorMessageFrom(e);
        return (items: const <FlightModel>[], currentPage: 1, lastPage: 1);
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

    final my = results[0] as FlightPage;
    final browse = results[1] as FlightPage;
    final crew = results[2] as FlightPage;
    final airports = results[3] as List<String>;

    final allFailed =
        my.items.isEmpty && browse.items.isEmpty && crew.items.isEmpty;

    emit(
      state.copyWith(
        loading: false,
        myFlights: my.items,
        myPage: my.currentPage,
        myLastPage: my.lastPage,
        browseFlights: browse.items,
        browsePage: browse.currentPage,
        browseLastPage: browse.lastPage,
        crewFlights: crew.items,
        crewPage: crew.currentPage,
        crewLastPage: crew.lastPage,
        airports: airports,
        error: allFailed ? firstError : null,
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore) return;

    emit(state.copyWith(loadingMore: true, error: null));

    final nextPage = state.currentPage + 1;

    try {
      final FlightPage page;
      switch (state.currentTab) {
        case FlightTab.mine:
          page = await _repository.getMyFlights(page: nextPage);
          emit(
            state.copyWith(
              loadingMore: false,
              myFlights: [...state.myFlights, ...page.items],
              myPage: page.currentPage,
              myLastPage: page.lastPage,
            ),
          );
        case FlightTab.browse:
          page = await _repository.browseFlights(page: nextPage);
          emit(
            state.copyWith(
              loadingMore: false,
              browseFlights: [...state.browseFlights, ...page.items],
              browsePage: page.currentPage,
              browseLastPage: page.lastPage,
            ),
          );
        case FlightTab.crew:
          page = await _repository.crewFlights(page: nextPage);
          emit(
            state.copyWith(
              loadingMore: false,
              crewFlights: [...state.crewFlights, ...page.items],
              crewPage: page.currentPage,
              crewLastPage: page.lastPage,
            ),
          );
      }
    } catch (e) {
      emit(state.copyWith(loadingMore: false, error: errorMessageFrom(e)));
    }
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

  Future<void> updateFlight(int id, PublishTripRequest request) async {
    emit(state.copyWith(publishing: true, error: null, successMessage: null));
    try {
      await _repository.updateFlight(id, request);
      emit(
        state.copyWith(
          publishing: false,
          showComposer: false,
          successMessage: 'updatedSuccessfully',
        ),
      );
      await initialize();
    } catch (e) {
      emit(state.copyWith(publishing: false, error: errorMessageFrom(e)));
    }
  }

  Future<void> deleteFlight(int id) async {
    emit(state.copyWith(loading: true, error: null, successMessage: null));
    try {
      await _repository.deleteFlight(id);
      emit(
        state.copyWith(
          loading: false,
          successMessage: 'deletedSuccessfully',
        ),
      );
      await initialize();
    } catch (e) {
      emit(state.copyWith(loading: false, error: errorMessageFrom(e)));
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
