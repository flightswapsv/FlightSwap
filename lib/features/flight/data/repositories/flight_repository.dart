import '../../../auth/data/repositories/auth_repository.dart';
import '../datasources/flight_remote_data_source.dart';
import '../models/flight_model.dart';
import '../models/publish_trip_request.dart';
import '../models/trip_details_model.dart';

typedef FlightPage = ({List<FlightModel> items, int currentPage, int lastPage});

class FlightRepository {
  FlightRepository(this.authRepository)
    : _remote = FlightRemoteDataSource(() => authRepository.token);

  final AuthRepository authRepository;
  final FlightRemoteDataSource _remote;

  Future<FlightPage> getMyFlights({int page = 1}) async {
    final result = await _remote.myFlights(page: page);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  Future<FlightPage> browseFlights({int page = 1, bool? isUrgent}) async {
    final result = await _remote.browseFlights(page: page, isUrgent: isUrgent);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  Future<FlightPage> savedFlights({int page = 1}) async {
    final result = await _remote.savedFlights(page: page);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  Future<void> addFavorite(int tripId) async {
    await _remote.addFavorite(tripId);
  }

  Future<void> removeFavorite(int tripId) async {
    await _remote.removeFavorite(tripId);
  }

  List<FlightModel> _parseList(List<dynamic> raw) => raw
      .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Future<void> publishFlight(PublishTripRequest request) async {
    try {
      await _remote.publishFlight(request);
    } catch (e) {

      if (request.flyType != null && request.flyType!.contains(',')) {
        final firstType = request.flyType!.split(',').first.trim();
        final fallbackRequest = request.copyWith(flyType: firstType);
        await _remote.publishFlight(fallbackRequest);
      } else {
        rethrow;
      }
    }
  }

  Future<void> updateFlight(int id, PublishTripRequest request) async {
    try {
      await _remote.updateFlight(id, request);
    } catch (e) {

      if (request.flyType != null && request.flyType!.contains(',')) {
        final firstType = request.flyType!.split(',').first.trim();
        final fallbackRequest = request.copyWith(flyType: firstType);
        await _remote.updateFlight(id, fallbackRequest);
      } else {
        rethrow;
      }
    }
  }

  Future<void> deleteFlight(int id) => _remote.deleteFlight(id);

  Future<TripDetailsModel> getTripDetails(int id) async {
    final result = await _remote.tripDetails(id);
    return TripDetailsModel.fromJson(result);
  }

  Future<List<String>> getAirports() async {
    final options = await authRepository.getRegistrationOptions();
    return options.airports.map((item) => item.label).toList();
  }

  Future<String> requestSwap({
    required int publishedTripId,
    int? requesterTripId,
    String message = '',
  }) {
    return _remote.requestSwap(
      publishedTripId: publishedTripId,
      requesterTripId: requesterTripId,
      message: message,
    );
  }

  Future<String> confirmSwap(int swapId) async {
    return _remote.confirmSwap(swapId);
  }

  Future<String> rejectSwap(int swapId, {String? reason}) async {
    return _remote.rejectSwap(swapId, reason: reason);
  }

  Future<FlightPage> getSwapHistory({int page = 1}) async {
    final result = await _remote.swapHistory(page: page);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  Future<FlightPage> searchByCardId(String cardId, {int page = 1}) async {
    final result = await _remote.searchTrips(cardId: cardId, page: page);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  Future<List<FlightModel>> getMatchingResults(int tripId) async {
    final result = await _remote.matchingResults(tripId);
    return _parseList(result);
  }
}
