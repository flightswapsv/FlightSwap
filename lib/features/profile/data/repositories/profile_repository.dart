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
    final response = await _remote.updateProfile(payload);
    final merged = _mergeWithCurrent(response, fallback: payload);
    final user = UserModel.fromJson(merged);
    await _authRepository.persistSession(user);
    return user;
  }

  Future<UserModel> updateVisibility({
    bool? profileVisible,
    bool? phoneVisible,
  }) async {
    final response = await _remote.updateVisibility(
      profileVisible: profileVisible,
      phoneVisible: phoneVisible,
    );
    final merged = _mergeWithCurrent(
      response,
      fallback: {
        if (profileVisible != null) 'profile_visible': profileVisible,
        if (phoneVisible != null) 'phone_visible': phoneVisible,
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
