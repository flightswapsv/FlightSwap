import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class SubscriptionRepository {
  SubscriptionRepository(this._authRepo)
      : _client = DioClient(tokenProvider: () => _authRepo.token).dio;

  final AuthRepository _authRepo;
  final Dio _client;

  Future<List<dynamic>> getPlans() async {
    final response = await _client.get(ApiEndpoints.subscriptionPlans);
    final map = ResponseParser.asMap(response.data);
    return map['data'] is List ? List<dynamic>.from(map['data']) : [];
  }

  Future<Map<String, dynamic>> subscribe(int planId, String paymentMethod) async {
    final response = await _client.post(
      ApiEndpoints.subscriptionSubscribe,
      data: {'plan_id': planId, 'payment_method': paymentMethod},
    );
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> getStatus() async {
    final response = await _client.get(ApiEndpoints.subscriptionStatus);
    return ResponseParser.asMap(response.data);
  }

  Future<Map<String, dynamic>> cancelSubscription() async {
    final response = await _client.post(ApiEndpoints.subscriptionCancel);
    return ResponseParser.asMap(response.data);
  }

  Future<List<dynamic>> getPaymentHistory({int page = 1, int perPage = 20}) async {
    final response = await _client.get(
      ApiEndpoints.paymentHistory,
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final map = ResponseParser.asMap(response.data);
    return map['data'] is List ? List<dynamic>.from(map['data']) : [];
  }
}
