import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';

class HistoryRemoteDataSource {
  HistoryRemoteDataSource(String? Function() tokenProvider)
    : _client = DioClient(tokenProvider: tokenProvider).dio;

  final Dio _client;

  Future<List<dynamic>> getHistoryTrips() async {
    final response = await _client.get(ApiEndpoints.swapHistory);
    return ResponseParser.dataList(response.data);
  }
}
