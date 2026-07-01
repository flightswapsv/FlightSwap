import 'package:equatable/equatable.dart';

import '../../auth/data/models/registration_options_model.dart';
import '../../auth/data/models/user_model.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.isLoading = false,
    this.isDeleting = false,
    this.error,
    this.successMessage,
    this.savingFields = const {},
    this.editingFields = const {},
    this.registrationOptions = const RegistrationOptionsData(),
  });

  final UserModel? user;
  final bool isLoading;
  final bool isDeleting;
  final String? error;
  final String? successMessage;
  final Set<String> savingFields;
  final Set<String> editingFields;
  final RegistrationOptionsData registrationOptions;

  ProfileState copyWith({
    UserModel? user,
    bool? isLoading,
    bool? isDeleting,
    String? error,
    String? successMessage,
    Set<String>? savingFields,
    Set<String>? editingFields,
    RegistrationOptionsData? registrationOptions,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isDeleting: isDeleting ?? this.isDeleting,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      savingFields: savingFields ?? this.savingFields,
      editingFields: editingFields ?? this.editingFields,
      registrationOptions: registrationOptions ?? this.registrationOptions,
    );
  }

  @override
  List<Object?> get props => [
    user,
    isLoading,
    isDeleting,
    error,
    successMessage,
    savingFields,
    editingFields,
    registrationOptions,
  ];
}
