import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  void checkSession() {
    emit(
      _repository.hasToken
          ? state.copyWith(
              status: AuthStatus.authenticated,
              user: _repository.currentUser,
            )
          : state.copyWith(status: AuthStatus.unauthenticated),
    );
  }

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(status: AuthStatus.loading, message: null));

    try {
      final user = await _repository.login(email: email, password: password);

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          message: 'Login successful',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: AuthStatus.error, message: errorMessageFrom(e)),
      );
    }
  }

  Future<void> register(Map<String, dynamic> payload) async {
    emit(state.copyWith(status: AuthStatus.loading, message: null));

    try {
      final result = await _repository.register(payload);
      final pendingUserId = _extractPendingUserId(result);
      final pendingEmail = _extractPendingEmail(result, payload);
      final pendingPassword = payload['password']?.toString().trim() ?? '';

      if (pendingUserId <= 0) {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            message:
                result['message']?.toString() ??
                'Registration succeeded but user ID was not returned',
            clearPendingUserId: true,
            clearPendingEmail: true,
            clearPendingPassword: true,
          ),
        );
        return;
      }

      if (pendingEmail.isEmpty || pendingPassword.isEmpty) {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            message: 'Email or password is missing after registration',
            clearPendingUserId: true,
            clearPendingEmail: true,
            clearPendingPassword: true,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.otpRequired,
          pendingUserId: pendingUserId,
          pendingEmail: pendingEmail,
          pendingPassword: pendingPassword,
          message: result['message']?.toString() ?? 'Registration successful',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: AuthStatus.error, message: errorMessageFrom(e)),
      );
    }
  }

  Future<void> verifyOtp(String otp) async {
    final normalizedOtp = otp.trim();
    final userId = state.pendingUserId;
    final pendingEmail = state.pendingEmail?.trim() ?? '';
    final pendingPassword = state.pendingPassword?.trim() ?? '';
    if (userId == null || userId <= 0) {
      emit(
        state.copyWith(status: AuthStatus.error, message: 'User ID is missing'),
      );
      return;
    }

    if (pendingEmail.isEmpty || pendingPassword.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.error,
          message: 'Email or password is missing',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, message: null));

    try {
      final verifyResult = await _repository.verifyOtp(
        userId: userId,
        otp: normalizedOtp,
      );
      if (!_isSuccessfulResponse(verifyResult)) {
        throw ApiException(
          verifyResult['message']?.toString() ?? 'OTP verification failed',
        );
      }

      try {
        final user = await _repository.login(
          email: pendingEmail,
          password: pendingPassword,
        );

        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            message:
                verifyResult['message']?.toString() ??
                'OTP verified successfully',
            clearPendingUserId: true,
            clearPendingEmail: true,
            clearPendingPassword: true,
          ),
        );
      } catch (e) {
        final loginMessage = errorMessageFrom(e);
        if (_isActivationPendingMessage(loginMessage)) {
          emit(
            state.copyWith(
              status: AuthStatus.activationPending,
              message: loginMessage,
              clearPendingUserId: true,
              clearPendingEmail: true,
              clearPendingPassword: true,
            ),
          );
          return;
        }

        rethrow;
      }
    } catch (e) {
      emit(
        state.copyWith(status: AuthStatus.error, message: errorMessageFrom(e)),
      );
    }
  }

  Future<void> resendOtp() async {
    final userId = state.pendingUserId;
    if (userId == null || userId <= 0) {
      emit(
        state.copyWith(status: AuthStatus.error, message: 'User ID is missing'),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, message: null));

    try {
      final result = await _repository.resendOtp(userId: userId);
      emit(
        state.copyWith(
          status: AuthStatus.otpRequired,
          message: result['message']?.toString() ?? 'OTP sent successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: AuthStatus.error, message: errorMessageFrom(e)),
      );
    }
  }

  Future<void> updateCurrentUser(UserModel user) async {
    await _repository.persistSession(user);
    emit(state.copyWith(status: AuthStatus.authenticated, user: user));
  }

  Future<void> logout() async {
    emit(state.copyWith(status: AuthStatus.loading, message: null));
    await _repository.logout();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        message: null,
        clearPendingUserId: true,
        clearPendingEmail: true,
        clearPendingPassword: true,
      ),
    );
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _extractPendingUserId(Map<String, dynamic> result) {
    final data = result['data'];
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final directId = _toInt(map['user_id'] ?? map['id']);
      if (directId > 0) return directId;

      final user = map['user'];
      if (user is Map) {
        final userMap = Map<String, dynamic>.from(user);
        final nestedId = _toInt(userMap['id'] ?? userMap['user_id']);
        if (nestedId > 0) return nestedId;
      }
    }

    return _toInt(result['user_id'] ?? result['id']);
  }

  String _extractPendingEmail(
    Map<String, dynamic> result,
    Map<String, dynamic> payload,
  ) {
    final data = result['data'];
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final directEmail = map['email']?.toString().trim() ?? '';
      if (directEmail.isNotEmpty) return directEmail;

      final user = map['user'];
      if (user is Map) {
        final nestedEmail = user['email']?.toString().trim() ?? '';
        if (nestedEmail.isNotEmpty) return nestedEmail;
      }
    }

    return payload['email']?.toString().trim() ?? '';
  }

  bool _isSuccessfulResponse(Map<String, dynamic> result) {
    final value = result['success'];
    if (value == null) return true;
    if (value is bool) return value;

    final normalized = value.toString().trim().toLowerCase();
    return normalized == 'true' ||
        normalized == '1' ||
        normalized == 'success' ||
        normalized == 'ok';
  }

  bool _isActivationPendingMessage(String message) {
    final normalized = message.trim().toLowerCase();
    return normalized.contains('inactive') ||
        normalized.contains('activate') ||
        normalized.contains('activation') ||
        normalized.contains('not active');
  }
}
