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
        state.rosterFlights.isEmpty &&
        state.savedFlights.isEmpty;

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

    Future<FlightPage> safeLoadRoster() async {
      // Mock roster flights list or load empty.
      // In a real app, this would load roster flights from repository.
      return (items: const <FlightModel>[], currentPage: 1, lastPage: 1);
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
      safeLoad(_repository.savedFlights),
      safeLoadRoster(),
      safeLoadAirports(),
    ]);

    final my = results[0] as FlightPage;
    final browse = results[1] as FlightPage;
    final crew = results[2] as FlightPage;
    final roster = results[3] as FlightPage;
    final airports = results[4] as List<String>;
    final allFailed =
        my.items.isEmpty && browse.items.isEmpty && crew.items.isEmpty && roster.items.isEmpty;

    emit(
      state.copyWith(
        loading: false,
        myFlights: my.items,
        myPage: my.currentPage,
        myLastPage: my.lastPage,
        browseFlights: browse.items,
        browsePage: browse.currentPage,
        browseLastPage: browse.lastPage,
        savedFlights: crew.items,
        savedPage: crew.currentPage,
        savedLastPage: crew.lastPage,
        rosterFlights: roster.items,
        rosterPage: roster.currentPage,
        rosterLastPage: roster.lastPage,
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
        case FlightTab.roster:
          // Mock loading more roster
          emit(
            state.copyWith(
              loadingMore: false,
              rosterPage: nextPage,
            ),
          );
        case FlightTab.saved:
          page = await _repository.savedFlights(page: nextPage);
          emit(
            state.copyWith(
              loadingMore: false,
              savedFlights: [...state.savedFlights, ...page.items],
              savedPage: page.currentPage,
              savedLastPage: page.lastPage,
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

  Future<String> confirmSwap(int swapId) async {
    try {
      final message = await _repository.confirmSwap(swapId);
      await initialize(isRefresh: true);
      return message;
    } catch (e) {
      throw errorMessageFrom(e);
    }
  }

  Future<String> rejectSwap(int swapId) async {
    try {
      final message = await _repository.rejectSwap(swapId);
      await initialize(isRefresh: true);
      return message;
    } catch (e) {
      throw errorMessageFrom(e);
    }
  }

  void clearMessages() =>
      emit(state.copyWith(error: null, successMessage: null));

  Future<void> toggleFavorite(int tripId, bool isFavorite) async {
    try {
      if (isFavorite) {
        await _repository.removeFavorite(tripId);
      } else {
        await _repository.addFavorite(tripId);
      }
      await initialize(isRefresh: true);
    } catch (e) {
      emit(state.copyWith(error: errorMessageFrom(e)));
    }
  }
}
