import 'package:equatable/equatable.dart';

import '../../auth/data/models/registration_options_model.dart';
import '../../auth/data/models/user_model.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.isLoading = false,
    this.error,
    this.savingFields = const {},
    this.editingFields = const {},
    this.registrationOptions = const RegistrationOptionsData(),
  });

  final UserModel? user;
  final bool isLoading;
  final String? error;
  final Set<String> savingFields;
  final Set<String> editingFields;
  final RegistrationOptionsData registrationOptions;

  ProfileState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    Set<String>? savingFields,
    Set<String>? editingFields,
    RegistrationOptionsData? registrationOptions,
    bool clearError = false,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      savingFields: savingFields ?? this.savingFields,
      editingFields: editingFields ?? this.editingFields,
      registrationOptions: registrationOptions ?? this.registrationOptions,
    );
  }

  @override
  List<Object?> get props => [
    user,
    isLoading,
    error,
    savingFields,
    editingFields,
    registrationOptions,
  ];
}
