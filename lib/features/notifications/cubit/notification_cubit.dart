import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../../core/services/notification_service.dart';
import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this._authRepository) : super(const NotificationState());

  final AuthRepository _authRepository;

  Future<void> initialize() async {
    try {

      print('🔥 NotificationCubit.initialize() start');
      await NotificationService.instance.initialize();

      print('🔥 NotificationService.initialize() done');


      NotificationService.instance.onTokenRefresh((token) {

        print('🔥 Token received via onTokenRefresh: $token');
        if (token.isNotEmpty && _authRepository.hasToken) {
          _sendTokenToServer(token);
        }
      });

      final token = await NotificationService.instance.getToken();

      emit(state.copyWith(token: token, initialized: true));

      if (token != null && token.isNotEmpty && _authRepository.hasToken) {
        await _sendTokenToServer(token);
      } else if (token == null) {

        print('🔥 Token is null, will use onTokenRefresh to register when available');

      }
    } catch (e) {

      print('🔥 NotificationCubit.initialize() error: $e');
      emit(state.copyWith(initialized: true));
    }
  }

  Future<void> registerToken() async {
    try {
      final token = state.token ?? await NotificationService.instance.getToken();
      if (token == null || token.isEmpty) return;
      if (!_authRepository.hasToken) return;

      emit(state.copyWith(token: token));
      await _sendTokenToServer(token);
    } catch (_) {}
  }

  Future<void> _sendTokenToServer(String token) async {
    try {
      final dio = DioClient(tokenProvider: () => _authRepository.token).dio;
      await dio.post(
        ApiEndpoints.registerDeviceToken,
        data: {'device_token': token},
      );
    } catch (_) {}
  }
}
