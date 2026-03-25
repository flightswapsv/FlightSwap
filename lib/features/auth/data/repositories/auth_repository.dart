import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository(this._remote);

  final AuthRemoteDataSource _remote;

  String? get token => HydratedBloc.storage.read('session_token') as String?;

  bool get hasToken => token != null && token!.isNotEmpty;

  UserModel? get currentUser {
    final json = HydratedBloc.storage.read('session_user');
    if (json is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(json));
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

  Future<void> persistSession(UserModel user) async {
    await HydratedBloc.storage.write(
      'session_token',
      user.token ?? token ?? '',
    );
    await HydratedBloc.storage.write('session_user', user.toJson());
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
