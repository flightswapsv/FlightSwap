import '../../../auth/data/models/registration_options_model.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../datasources/flight_remote_data_source.dart';
import '../models/flight_model.dart';
import '../models/publish_trip_request.dart';
import '../models/trip_details_model.dart';

class FlightRepository {
  FlightRepository(this.authRepository)
    : _remote = FlightRemoteDataSource(() => authRepository.token);

  final AuthRepository authRepository;
  final FlightRemoteDataSource _remote;

  Future<List<FlightModel>> getMyFlights() async {
    final result = await _remote.myFlights();
    return result
        .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<FlightModel>> browseFlights() async {
    final result = await _remote.browseFlights();
    return result
        .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<FlightModel>> crewFlights() async {
    final result = await _remote.crewFlights();
    return result
        .map((e) => FlightModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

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
