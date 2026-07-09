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

  // Password Reset
  Future<Map<String, dynamic>> forgotPassword(String email) {
    return _remote.forgotPassword(email);
  }

  Future<Map<String, dynamic>> validateResetToken(String email, String token) {
    return _remote.validateResetToken(email, token);
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) {
    return _remote.resetPassword(
      email: email,
      token: token,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) {
    return _remote.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      newPasswordConfirmation: newPasswordConfirmation,
    );
  }

  // Biometric
  Future<Map<String, dynamic>> setupBiometricCode({
    required String code,
    required String codeConfirmation,
  }) {
    return _remote.setupBiometricCode(
      code: code,
      codeConfirmation: codeConfirmation,
    );
  }

  Future<UserModel> loginWithBiometricCode({
    required String email,
    required String code,
  }) async {
    final json = await _remote.loginWithBiometricCode(email: email, code: code);
    final user = UserModel.fromJson(json);
    await persistSession(user);
    return user;
  }

  Future<Map<String, dynamic>> setupFaceId({
    required String publicKey,
    required String deviceId,
  }) {
    return _remote.setupFaceId(publicKey: publicKey, deviceId: deviceId);
  }

  Future<UserModel> loginWithFaceId({
    required String email,
    required String deviceId,
    required String signature,
  }) async {
    final json = await _remote.loginWithFaceId(
      email: email,
      deviceId: deviceId,
      signature: signature,
    );
    final user = UserModel.fromJson(json);
    await persistSession(user);
    return user;
  }

  Future<Map<String, dynamic>> getBiometricStatus() {
    return _remote.getBiometricStatus();
  }

  Future<Map<String, dynamic>> disableBiometric() {
    return _remote.disableBiometric();
  }
}
