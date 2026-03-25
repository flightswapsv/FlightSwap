import 'package:equatable/equatable.dart';

import '../data/models/user_model.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  otpRequired,
  activationPending,
  error,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.message,
    this.pendingUserId,
    this.pendingEmail,
    this.pendingPassword,
  });

  final AuthStatus status;
  final UserModel? user;
  final String? message;
  final int? pendingUserId;
  final String? pendingEmail;
  final String? pendingPassword;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? message,
    int? pendingUserId,
    String? pendingEmail,
    String? pendingPassword,
    bool clearUser = false,
    bool clearMessage = false,
    bool clearPendingUserId = false,
    bool clearPendingEmail = false,
    bool clearPendingPassword = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      message: clearMessage ? null : (message ?? this.message),
      pendingUserId: clearPendingUserId
          ? null
          : (pendingUserId ?? this.pendingUserId),
      pendingEmail: clearPendingEmail
          ? null
          : (pendingEmail ?? this.pendingEmail),
      pendingPassword: clearPendingPassword
          ? null
          : (pendingPassword ?? this.pendingPassword),
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    message,
    pendingUserId,
    pendingEmail,
    pendingPassword,
  ];
}
