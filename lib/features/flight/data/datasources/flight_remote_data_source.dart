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
    return _readBrowseList(response.data);
  }

  Future<List<dynamic>> crewFlights() async {
    final response = await _client.get(ApiEndpoints.swapHistory);
    return _readList(response.data);
  }

  Future<void> publishFlight(PublishTripRequest request) async {
    // The current mobile API contract accepts JSON only for publish-trip.
    // Keep the picker in the UI for now, but send the proven JSON payload
    // until the backend documents a supported image field.
    await _client.post(ApiEndpoints.publishTrip, data: request.toJson());
  }

  Future<Map<String, dynamic>> tripDetails(int id) async {
    final response = await _client.get(ApiEndpoints.tripDetails(id));
    return ResponseParser.dataMap(response.data);
  }

  Future<String> requestSwap({
    required int publishedTripId,
    required int requesterTripId,
    required String message,
  }) async {
    final response = await _client.post(
      ApiEndpoints.requestSwap,
      data: {
        'published_trip_id': publishedTripId,
        'requester_trip_id': requesterTripId,
        'message': message.trim(),
      },
    );
    return ResponseParser.message(
      response.data,
      fallback: 'swapRequestWasSent',
    );
  }

  List<dynamic> _readList(dynamic data) {
    return ResponseParser.dataList(data);
  }

  List<dynamic> _readBrowseList(dynamic data) {
    final direct = _readList(data);
    if (direct.isNotEmpty) return direct;
    return _findNestedMapList(data);
  }

  List<dynamic> _findNestedMapList(dynamic node, {int depth = 0}) {
    if (depth > 8 || node == null) return const <dynamic>[];

    final directList = ResponseParser.asMapList(node);
    if (directList.isNotEmpty) return directList;

    if (node is List) {
      for (final value in node) {
        final nestedList = _findNestedMapList(value, depth: depth + 1);
        if (nestedList.isNotEmpty) return nestedList;
      }
      return const <dynamic>[];
    }

    final map = ResponseParser.asMap(node);
    if (map.isEmpty) return const <dynamic>[];

    const preferredKeys = <String>[
      'items',
      'trips',
      'browse_trips',
      'available_trips',
      'published_trips',
      'results',
      'data',
    ];

    for (final key in preferredKeys) {
      final nestedList = _findNestedMapList(map[key], depth: depth + 1);
      if (nestedList.isNotEmpty) return nestedList;
    }

    for (final value in map.values) {
      final nestedList = _findNestedMapList(value, depth: depth + 1);
      if (nestedList.isNotEmpty) return nestedList;
    }

    return const <dynamic>[];
  }
}
