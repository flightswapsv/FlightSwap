import 'package:dio/dio.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_endpoints.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/registration_options_model.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository(this._remote);

  final AuthRemoteDataSource _remote;

  String? get token {
    try {
      final value = HydratedBloc.storage.read('session_token');
      if (value == null) return null;
      final text = value.toString().trim();
      return text.isEmpty ? null : text;
    } catch (_) {
      return null;
    }
  }

  bool get hasToken => token != null && token!.isNotEmpty;

  UserModel? get currentUser {
    try {
      final json = HydratedBloc.storage.read('session_user');
      if (json is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(json));
      }
    } catch (_) {
      try {
        HydratedBloc.storage.delete('session_user');
      } catch (_) {}
    }
    return null;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final json = await _remote.login(email: email, password: password);

    final user = UserModel.fromJson(json);

    await persistSession(user);

    return user;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) {
    return _remote.register(payload);
  }

  Future<Map<String, dynamic>> verifyOtp({
    required int userId,
    required String otp,
  }) {
    return _remote.verifyOtp(userId: userId, otp: otp);
  }

  Future<Map<String, dynamic>> resendOtp({required int userId}) {
    return _remote.resendOtp(userId: userId);
  }

  Future<RegistrationOptionsData> getRegistrationOptions({int? airlineId}) {
    return _remote.getRegistrationOptions(airlineId: airlineId);
  }

  Future<void> persistSession(UserModel user) async {
    await HydratedBloc.storage.write(
      'session_token',
      user.token ?? token ?? '',
    );
    await HydratedBloc.storage.write('session_user', user.toJson());
  }

  Future<bool> refreshToken() async {
    try {
      final currentToken = token;
      if (currentToken == null || currentToken.isEmpty) return false;

      final dio = Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          headers: {
            'Authorization': 'Bearer $currentToken',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await dio.post(ApiEndpoints.refreshToken);
      final data = response.data;

      String? newToken;
      if (data is Map) {
        final inner = data['data'];
        if (inner is Map) newToken = inner['token']?.toString();
        newToken ??= data['token']?.toString();
      }

      if (newToken == null || newToken.isEmpty) return false;

      await HydratedBloc.storage.write('session_token', newToken);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    final currentToken = token;

    if (currentToken != null && currentToken.isNotEmpty) {
      try {
        await _remote.logout(currentToken);
      } catch (_) {}
    }

    await HydratedBloc.storage.delete('session_token');
    await HydratedBloc.storage.delete('session_user');
  }
}
