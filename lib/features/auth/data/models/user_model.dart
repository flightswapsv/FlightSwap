import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.token,
    this.firebaseUid,
    this.employeeId,
    this.deviceToken,
    this.countryBase,
    this.airlineId,
    this.airlineName,
    this.airlineCode,
    this.planeTypeId,
    this.planeTypeName,
    this.positionId,
    this.positionName,
    this.status,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    this.otpExpiresAt,
    this.createdAt,
    this.updatedAt,
    this.profileVisible,
    this.phoneVisible,
    this.profileImageUrl,
  });

  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? token;
  final String? firebaseUid;
  final String? employeeId;
  final String? deviceToken;
  final String? countryBase;
  final int? airlineId;
  final String? airlineName;
  final String? airlineCode;
  final int? planeTypeId;
  final String? planeTypeName;
  final int? positionId;
  final String? positionName;
  final String? status;
  final String? emailVerifiedAt;
  final String? phoneVerifiedAt;
  final String? otpExpiresAt;
  final String? createdAt;
  final String? updatedAt;
  final bool? profileVisible;
  final bool? phoneVisible;
  final String? profileImageUrl;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final root = Map<String, dynamic>.from(json);

    final data = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'] as Map)
        : root;

    final user = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data;
    final airline = user['airline'] is Map
        ? Map<String, dynamic>.from(user['airline'] as Map)
        : const <String, dynamic>{};
    final planeType = user['plane_type'] is Map
        ? Map<String, dynamic>.from(user['plane_type'] as Map)
        : const <String, dynamic>{};
    final positionRaw = user['position'];

    return UserModel(
      id: _toInt(user['id']),
      fullName: _readFullName(user),
      email: (user['email'] ?? '').toString(),
      phone: user['phone']?.toString(),
      token: (data['token'] ?? root['token'] ?? user['token'])?.toString(),
      firebaseUid: user['firebase_uid']?.toString(),
      employeeId: user['employee_id']?.toString(),
      deviceToken: user['device_token']?.toString(),
      countryBase:
          (user['country_base'] ?? user['country'] ?? user['base_airport'])
              ?.toString(),
      airlineId: _toNullableInt(
          user['airline_id'] ?? user['company_id'] ?? airline['id']),
      airlineName: (airline['name'] ??
              user['airline_name'] ??
              user['company_name'])
          ?.toString(),
      airlineCode: (airline['code'] ??
              airline['iata_code'] ??
              user['airline_code'] ??
              user['company_code'])
          ?.toString(),
      planeTypeId: _toNullableInt(user['plane_type_id'] ?? planeType['id']),
      planeTypeName: (planeType['name'] ?? user['plane_type_name'])?.toString(),
      positionId: _readPositionId(user, positionRaw),
      positionName: _readPositionName(user, positionRaw),
      status: _readStatus(user),
      emailVerifiedAt: user['email_verified_at']?.toString(),
      phoneVerifiedAt: user['phone_verified_at']?.toString(),
      otpExpiresAt: user['otp_expires_at']?.toString(),
      createdAt: user['created_at']?.toString(),
      updatedAt: user['updated_at']?.toString(),
      profileVisible: _toNullableBool(user['profile_visible']),
      phoneVisible: _toNullableBool(user['phone_visible']),
      profileImageUrl: _readProfileImage(user),
    );
  }

  UserModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? token,
    String? firebaseUid,
    String? employeeId,
    String? deviceToken,
    String? countryBase,
    int? airlineId,
    String? airlineName,
    String? airlineCode,
    int? planeTypeId,
    String? planeTypeName,
    int? positionId,
    String? positionName,
    String? status,
    String? emailVerifiedAt,
    String? phoneVerifiedAt,
    String? otpExpiresAt,
    String? createdAt,
    String? updatedAt,
    bool? profileVisible,
    bool? phoneVisible,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      token: token ?? this.token,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      employeeId: employeeId ?? this.employeeId,
      deviceToken: deviceToken ?? this.deviceToken,
      countryBase: countryBase ?? this.countryBase,
      airlineId: airlineId ?? this.airlineId,
      airlineName: airlineName ?? this.airlineName,
      airlineCode: airlineCode ?? this.airlineCode,
      planeTypeId: planeTypeId ?? this.planeTypeId,
      planeTypeName: planeTypeName ?? this.planeTypeName,
      positionId: positionId ?? this.positionId,
      positionName: positionName ?? this.positionName,
      status: status ?? this.status,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      otpExpiresAt: otpExpiresAt ?? this.otpExpiresAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profileVisible: profileVisible ?? this.profileVisible,
      phoneVisible: phoneVisible ?? this.phoneVisible,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'token': token,
      'firebase_uid': firebaseUid,
      'employee_id': employeeId,
      'device_token': deviceToken,
      'country_base': countryBase,
      'airline_id': airlineId,
      'airline_name': airlineName,
      'airline_code': airlineCode,
      'plane_type_id': planeTypeId,
      'plane_type_name': planeTypeName,
      'position_id': positionId,
      'position_name': positionName,
      'status': status,
      'email_verified_at': emailVerifiedAt,
      'phone_verified_at': phoneVerifiedAt,
      'otp_expires_at': otpExpiresAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'profile_visible': profileVisible,
      'phone_visible': phoneVisible,
      'profile_image_url': profileImageUrl,
    };
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _readStatus(Map<String, dynamic> user) {
    final direct =
        (user['status'] ?? user['account_status'])?.toString().trim() ?? '';
    if (direct.isNotEmpty) return direct;

    final isActive = _toNullableBool(user['is_active'] ?? user['active']);
    if (isActive == true) return 'active';
    if (isActive == false) return 'inactive';
    return null;
  }

  static String _readFullName(Map<String, dynamic> user) {
    final direct = (user['full_name'] ?? user['name'] ?? '').toString().trim();
    if (direct.isNotEmpty) return direct;

    final firstName = (user['first_name'] ?? '').toString().trim();
    final lastName = (user['last_name'] ?? '').toString().trim();
    return [firstName, lastName].where((part) => part.isNotEmpty).join(' ');
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static int? _readPositionId(Map<String, dynamic> user, dynamic positionRaw) {
    final direct = _toNullableInt(user['position_id']);
    if (direct != null) return direct;

    if (positionRaw is Map) {
      return _toNullableInt(positionRaw['id']);
    }

    return _toNullableInt(positionRaw);
  }

  static String? _readPositionName(
    Map<String, dynamic> user,
    dynamic positionRaw,
  ) {
    String? normalize(dynamic value) {
      final text = value?.toString().trim() ?? '';
      return text.isEmpty ? null : text;
    }

    if (positionRaw is Map) {
      final map = Map<String, dynamic>.from(positionRaw);
      for (final key in const [
        'name',
        'title',
        'label',
        'position_name',
        'job_title',
        'role',
      ]) {
        final resolved = normalize(map[key]);
        if (resolved != null) return resolved;
      }
    }

    if (positionRaw is String) {
      final resolved = normalize(positionRaw);
      if (resolved != null) return resolved;
    }

    for (final key in const [
      'position_name',
      'position',
      'position_title',
      'job_title',
      'crew_position',
      'role',
      'rank',
    ]) {
      final resolved = normalize(user[key]);
      if (resolved != null) return resolved;
    }

    return null;
  }

  static String? _readProfileImage(Map<String, dynamic> user) {
    for (final key in const [
      'profile_image_url',
      'profile_image',
      'avatar_url',
      'avatar',
      'image_url',
      'image',
      'photo_url',
      'photo',
      'picture',
      'profile_picture',
    ]) {
      final resolved = _readImageValue(user[key]);
      if (resolved != null && resolved.isNotEmpty) return resolved;
    }

    final media = user['media'];
    if (media is Map) {
      final resolved = _readImageValue(media);
      if (resolved != null && resolved.isNotEmpty) return resolved;
    }

    return null;
  }

  static String? _readImageValue(dynamic value) {
    if (value == null) return null;

    if (value is String) {
      final text = value.trim();
      return text.isEmpty ? null : text;
    }

    if (value is Map) {
      final map = Map<String, dynamic>.from(value);
      for (final key in const [
        'url',
        'path',
        'src',
        'link',
        'original_url',
        'full_url',
      ]) {
        final text = map[key]?.toString().trim() ?? '';
        if (text.isNotEmpty) return text;
      }
    }

    return null;
  }

  static bool? _toNullableBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;

    final normalized = value.toString().trim().toLowerCase();
    if ({'1', 'true', 'yes'}.contains(normalized)) return true;
    if ({'0', 'false', 'no'}.contains(normalized)) return false;
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    phone,
    token,
    firebaseUid,
    employeeId,
    deviceToken,
    countryBase,
    airlineId,
    airlineName,
    airlineCode,
    planeTypeId,
    planeTypeName,
    positionId,
    positionName,
    status,
    emailVerifiedAt,
    phoneVerifiedAt,
    otpExpiresAt,
    createdAt,
    updatedAt,
    profileVisible,
    phoneVisible,
    profileImageUrl,
  ];
}
