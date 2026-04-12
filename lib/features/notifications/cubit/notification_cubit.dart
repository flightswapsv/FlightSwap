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
      await NotificationService.instance.initialize();
      final token = await NotificationService.instance.getToken();

      if (token != null && token.isNotEmpty && _authRepository.hasToken) {
        try {
          final dio = DioClient(tokenProvider: () => _authRepository.token).dio;
          await dio.post(
            ApiEndpoints.registerDeviceToken,
            data: {'device_token': token},
          );
        } catch (_) {}
      }

      emit(state.copyWith(token: token, initialized: true));
    } catch (_) {
      emit(state.copyWith(initialized: true));
    }
  }
}
