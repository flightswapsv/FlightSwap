import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../models/publish_trip_request.dart';

class FlightRemoteDataSource {
  FlightRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<List<dynamic>> myFlights() async {
    final response = await _client.get(ApiEndpoints.myTrips);
    return _readList(response.data);
  }

  Future<List<dynamic>> browseFlights() async {
    final response = await _client.get(ApiEndpoints.browseTrips);
    return _readList(response.data);
  }

  Future<List<dynamic>> crewFlights() async {
    final response = await _client.get(ApiEndpoints.vacationSwaps);
    return _readList(response.data);
  }

  Future<void> publishFlight(PublishTripRequest request) async {
    // The current mobile API contract accepts JSON only for publish-trip.
    // Keep the picker in the UI for now, but send the proven JSON payload
    // until the backend documents a supported image field.
    await _client.post(ApiEndpoints.publishTrip, data: request.toJson());
  }

  List<dynamic> _readList(dynamic data) {
    return ResponseParser.dataList(data);
  }
}
