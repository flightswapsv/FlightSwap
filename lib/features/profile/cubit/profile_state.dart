import 'package:equatable/equatable.dart';

import '../../auth/data/models/user_model.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.isLoading = false,
    this.error,
    this.savingFields = const {},
    this.editingFields = const {},
  });

  final UserModel? user;
  final bool isLoading;
  final String? error;
  final Set<String> savingFields;
  final Set<String> editingFields;

  ProfileState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    Set<String>? savingFields,
    Set<String>? editingFields,
    bool clearError = false,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      savingFields: savingFields ?? this.savingFields,
      editingFields: editingFields ?? this.editingFields,
    );
  }

  @override
  List<Object?> get props => [
    user,
    isLoading,
    error,
    savingFields,
    editingFields,
  ];
}
