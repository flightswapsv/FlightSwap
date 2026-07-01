import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/registration_options_model.dart';
import '../../auth/data/models/user_model.dart';
import '../data/repositories/profile_repository.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required ProfileRepository repository,
    required AuthCubit authCubit,
  }) : _repository = repository,
       _authCubit = authCubit,
       super(const ProfileState());

  final ProfileRepository _repository;
  final AuthCubit _authCubit;

  Future<void> load() async {
    emit(
      state.copyWith(
        user: _repository.currentUser,
        isLoading: true,
        clearError: true,
      ),
    );

    try {
      final results = await Future.wait([
        _repository.fetchCurrentUser(),
        _repository.getRegistrationOptions(),
      ]);

      final user = results[0] as UserModel?;
      final options = results[1] as RegistrationOptionsData;

      emit(
        state.copyWith(
          user: user,
          registrationOptions: options,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          user: _repository.currentUser,
          isLoading: false,
          error: errorMessageFrom(e),
        ),
      );
    }
  }

  void toggleEditing(String field) {
    final editing = Set<String>.from(state.editingFields);

    if (editing.contains(field)) {
      editing.remove(field);
    } else {
      editing.add(field);
    }

    emit(state.copyWith(editingFields: editing, clearError: true));
  }

  Future<void> saveField({
    required String key,
    required dynamic value,
    Map<String, dynamic> extras = const {},
  }) async {
    final saving = Set<String>.from(state.savingFields)..add(key);

    emit(state.copyWith(savingFields: saving, clearError: true));

    try {
      final user = await _repository.updateSingleField(
        key: key,
        value: value,
        extras: extras,
      );

      final editing = Set<String>.from(state.editingFields)..remove(key);
      final updatedSaving = Set<String>.from(state.savingFields)..remove(key);

      await _authCubit.updateCurrentUser(user);

      emit(
        state.copyWith(
          user: user,
          editingFields: editing,
          savingFields: updatedSaving,
          clearError: true,
        ),
      );
    } catch (e) {
      final updatedSaving = Set<String>.from(state.savingFields)..remove(key);

      emit(
        state.copyWith(savingFields: updatedSaving, error: errorMessageFrom(e)),
      );
    }
  }

  Future<void> updateVisibility({
    bool? profileVisible,
    bool? phoneVisible,
  }) async {
    final savingField = profileVisible != null
        ? 'profile_visible'
        : 'phone_visible';

    final saving = Set<String>.from(state.savingFields)..add(savingField);

    emit(state.copyWith(savingFields: saving, clearError: true));

    try {
      final user = await _repository.updateVisibility(
        profileVisible: profileVisible,
        phoneVisible: phoneVisible,
      );

      final updatedSaving = Set<String>.from(state.savingFields)
        ..remove(savingField);

      await _authCubit.updateCurrentUser(user);

      emit(
        state.copyWith(
          user: user,
          savingFields: updatedSaving,
          clearError: true,
        ),
      );
    } catch (e) {
      final updatedSaving = Set<String>.from(state.savingFields)
        ..remove(savingField);

      emit(
        state.copyWith(savingFields: updatedSaving, error: errorMessageFrom(e)),
      );
    }
  }

  Future<bool> deleteAccount() async {
    emit(state.copyWith(isDeleting: true, clearError: true, clearSuccess: true));
    try {
      final message = await _repository.deleteAccount();
      emit(state.copyWith(
        isDeleting: false,
        successMessage: message.isNotEmpty ? message : null,
      ));
      // انتظر قليلاً لإظهار الرسالة قبل الانتقال لصفحة تسجيل الدخول
      await Future.delayed(const Duration(milliseconds: 1500));
      await _authCubit.logout();
      return true;
    } catch (e) {
      emit(state.copyWith(isDeleting: false, error: errorMessageFrom(e)));
      return false;
    }
  }

  Future<bool> saveProfileImage(String imagePath) async {
    const savingField = 'profile_image';
    final saving = Set<String>.from(state.savingFields)..add(savingField);

    emit(state.copyWith(savingFields: saving, clearError: true));

    try {
      final user = await _repository.updateProfileImage(imagePath);
      final updatedSaving = Set<String>.from(state.savingFields)
        ..remove(savingField);

      await _authCubit.updateCurrentUser(user);

      emit(
        state.copyWith(
          user: user,
          savingFields: updatedSaving,
          clearError: true,
        ),
      );
      return true;
    } catch (e) {
      final updatedSaving = Set<String>.from(state.savingFields)
        ..remove(savingField);

      emit(
        state.copyWith(savingFields: updatedSaving, error: errorMessageFrom(e)),
      );
      return false;
    }
  }
}
