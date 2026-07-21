import 'dart:io';
import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../models/publish_trip_request.dart';

typedef PagedResult = ({List<dynamic> items, int currentPage, int lastPage});

class FlightRemoteDataSource {
  FlightRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<PagedResult> myFlights({int page = 1}) async {
    final response = await _client.get(
      ApiEndpoints.myTrips,
      queryParameters: {'page': page, 'per_page': 20},
    );
    return _readPaged(response.data, browse: false);
  }

  Future<PagedResult> browseFlights({int page = 1, bool? isUrgent}) async {
    final response = await _client.get(
      ApiEndpoints.browseTrips,
      queryParameters: {
        'page': page,
        'per_page': 20,
        if (isUrgent == true) 'is_urgent': true,
      },
    );
    return _readPaged(response.data, browse: true);
  }

  Future<PagedResult> savedFlights({int page = 1}) async {
    final response = await _client.get(
      ApiEndpoints.favorites,
      queryParameters: {'page': page},
    );
    return _readPaged(response.data, browse: false);
  }

  Future<void> addFavorite(int tripId) async {
    await _client.post(ApiEndpoints.favorite(tripId));
  }

  Future<void> removeFavorite(int tripId) async {
    await _client.delete(ApiEndpoints.favorite(tripId));
  }

  bool _isUploadableLocalFile(String? path) {
    if (path == null || path.trim().isEmpty) return false;
    final normalized = path.replaceAll('\\', '/');
    if (normalized.startsWith('assets/')) return false;
    return File(path).existsSync();
  }

  Future<void> publishFlight(PublishTripRequest request) async {
    final canUploadImage = _isUploadableLocalFile(request.imagePath);
    if (!canUploadImage) {
      await _client.post(ApiEndpoints.publishTrip, data: request.toJson());
      return;
    }

    final json = request.toJson();
    final formData = FormData.fromMap({
      ...json,
      'image_path': await MultipartFile.fromFile(
        request.imagePath!,
        filename: request.imageFileName,
      ),
    });

    await _client.post(ApiEndpoints.publishTrip, data: formData);
  }

  Future<void> updateFlight(int id, PublishTripRequest request) async {
    final isNewLocalFile = _isUploadableLocalFile(request.imagePath);

    if (isNewLocalFile) {

      final json = request.toJson();
      final formData = FormData.fromMap({
        ...json,
        'image_path': await MultipartFile.fromFile(
          request.imagePath!,
          filename: request.imageFileName,
        ),
        '_method': 'PUT',
      });
      await _client.post(ApiEndpoints.publishTripById(id), data: formData);
    } else {
      await _client.put(
        ApiEndpoints.publishTripById(id),
        data: request.toJson(),
      );
    }
  }

  Future<void> deleteFlight(int id) async {
    await _client.delete(ApiEndpoints.publishTripById(id));
  }

  Future<Map<String, dynamic>> tripDetails(int id) async {
    final response = await _client.get(ApiEndpoints.tripDetails(id));
    return ResponseParser.dataMap(response.data);
  }

  Future<String> requestSwap({
    required int publishedTripId,
    int? requesterTripId,
    String message = '',
  }) async {
    final response = await _client.post(
      ApiEndpoints.requestSwap,
      data: {
        'published_trip_id': publishedTripId,
        if (requesterTripId != null) 'requester_trip_id': requesterTripId,
        if (message.trim().isNotEmpty) 'message': message.trim(),
      },
    );
    return ResponseParser.message(
      response.data,
      fallback: 'swapRequestWasSent',
    );
  }

  Future<String> confirmSwap(int swapId) async {
    final response = await _client.post(ApiEndpoints.confirmSwap(swapId));
    return ResponseParser.message(
      response.data,
      fallback: 'swapConfirmed',
    );
  }

  Future<String> rejectSwap(int swapId, {String? reason}) async {
    final response = await _client.post(
      ApiEndpoints.rejectSwap(swapId),
      data: {
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    return ResponseParser.message(
      response.data,
      fallback: 'swapRejected',
    );
  }

  Future<PagedResult> swapHistory({int page = 1}) async {
    final response = await _client.get(
      ApiEndpoints.swapHistory,
      queryParameters: {'page': page, 'per_page': 20},
    );
    return _readPaged(response.data, browse: false);
  }

  Future<PagedResult> searchTrips({
    String? cardId,
    int page = 1,
  }) async {
    final response = await _client.get(
      ApiEndpoints.searchTrips,
      queryParameters: {
        'page': page,
        if (cardId != null && cardId.trim().isNotEmpty) 'card_id': cardId.trim(),
      },
    );
    return _readPaged(response.data, browse: true);
  }

  Future<List<dynamic>> matchingResults(int tripId) async {
    final response = await _client.get(
      ApiEndpoints.tripMatchingResults(tripId),
    );
    return ResponseParser.dataList(response.data);
  }

  PagedResult _readPaged(dynamic data, {required bool browse}) {
    final items = browse ? _readBrowseList(data) : _readList(data);
    final pagination = _extractPagination(data);
    return (
      items: items,
      currentPage: pagination.$1,
      lastPage: pagination.$2,
    );
  }

  (int, int) _extractPagination(dynamic data) =>
      ResponseParser.extractPagination(data);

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
