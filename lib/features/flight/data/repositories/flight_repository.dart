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

  Future<FlightPage> browseFlights({int page = 1}) async {
    final result = await _remote.browseFlights(page: page);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  Future<FlightPage> crewFlights({int page = 1}) async {
    final result = await _remote.crewFlights(page: page);
    return (
      items: _parseList(result.items),
      currentPage: result.currentPage,
      lastPage: result.lastPage,
    );
  }

  List<FlightModel> _parseList(List<dynamic> raw) => raw
      .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Future<void> publishFlight(PublishTripRequest request) =>
      _remote.publishFlight(request);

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
    required int requesterTripId,
    required String message,
  }) {
    return _remote.requestSwap(
      publishedTripId: publishedTripId,
      requesterTripId: requesterTripId,
      message: message,
    );
  }
}
