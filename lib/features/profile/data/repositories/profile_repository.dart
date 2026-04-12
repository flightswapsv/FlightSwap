import '../../../auth/data/models/registration_options_model.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepository {
  ProfileRepository({
    required ProfileRemoteDataSource remote,
    required AuthRepository authRepository,
  }) : _remote = remote,
       _authRepository = authRepository;

  final ProfileRemoteDataSource _remote;
  final AuthRepository _authRepository;

  Future<RegistrationOptionsData> getRegistrationOptions() {
    return _authRepository.getRegistrationOptions();
  }

  UserModel? get currentUser => _authRepository.currentUser;

  Future<UserModel?> fetchCurrentUser() async {
    final response = await _remote.getCurrentProfile();
    final merged = _mergeWithCurrent(response);
    final user = UserModel.fromJson(merged);
    await _authRepository.persistSession(user);
    return user;
  }

  Future<UserModel> updateSingleField({
    required String key,
    required dynamic value,
  }) async {
    final normalizedValue = switch (key) {
      'airline_id' => int.tryParse(value?.toString() ?? '') ?? value,
      _ => value,
    };
    final payload = {key: normalizedValue};
    final fallback = <String, dynamic>{
      ...payload,
      if (key == 'country_base') 'country': normalizedValue,
      if (key == 'country_base') 'base_airport': normalizedValue,
    };
    final response = await _remote.updateProfile(payload);
    final merged = _mergeWithCurrent(response, fallback: fallback);
    final parsedUser = UserModel.fromJson(merged);
    final user = key == 'country_base'
        ? parsedUser.copyWith(countryBase: normalizedValue?.toString())
        : parsedUser;
    await _authRepository.persistSession(user);
    return user;
  }

  Future<UserModel> updateVisibility({
    bool? profileVisible,
    bool? phoneVisible,
  }) async {
    final visibilityFallback = <String, dynamic>{
      'profile_visible': profileVisible,
      'phone_visible': phoneVisible,
    }..removeWhere((_, value) => value == null);

    final response = await _remote.updateVisibility(
      profileVisible: profileVisible,
      phoneVisible: phoneVisible,
    );
    final merged = _mergeWithCurrent(response, fallback: visibilityFallback);
    final user = UserModel.fromJson(merged);
    await _authRepository.persistSession(user);
    return user;
  }

  Future<UserModel> updateProfileImage(String imagePath) async {
    final response = await _remote.updateProfileImage(imagePath);
    final merged = _mergeWithCurrent(
      response,
      fallback: {
        'profile_image_url': imagePath,
        'profile_image': imagePath,
        'avatar_url': imagePath,
      },
    );
    final user = UserModel.fromJson(merged);
    await _authRepository.persistSession(user);
    return user;
  }

  Map<String, dynamic> _mergeWithCurrent(
    Map<String, dynamic> response, {
    Map<String, dynamic> fallback = const {},
  }) {
    final current = currentUser;
    final currentJson = current?.toJson() ?? <String, dynamic>{};

    final data = response['data'];
    final responseUser = data is Map && data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : (data is Map ? Map<String, dynamic>.from(data) : response);

    final mergedUser = <String, dynamic>{
      ...currentJson,
      ...fallback,
      ...responseUser,
    };

    return {'token': current?.token, 'user': mergedUser};
  }
}
