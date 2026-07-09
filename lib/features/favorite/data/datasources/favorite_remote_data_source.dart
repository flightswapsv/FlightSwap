import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';

class FavoriteRemoteDataSource {
  FavoriteRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<List<dynamic>> getFavoriteTrips() async {
    final response = await _client.get(ApiEndpoints.favorites);
    return ResponseParser.dataList(response.data);
  }
}
