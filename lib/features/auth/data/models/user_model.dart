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
    final position = user['position'] is Map
        ? Map<String, dynamic>.from(user['position'] as Map)
        : const <String, dynamic>{};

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
      airlineId: _toNullableInt(user['airline_id'] ?? airline['id']),
      airlineName: (airline['name'] ?? user['airline_name'])?.toString(),
      planeTypeId: _toNullableInt(user['plane_type_id'] ?? planeType['id']),
      planeTypeName: (planeType['name'] ?? user['plane_type_name'])?.toString(),
      positionId: _toNullableInt(user['position_id'] ?? position['id']),
      positionName: (position['name'] ?? user['position_name'])?.toString(),
      status: user['status']?.toString(),
      emailVerifiedAt: user['email_verified_at']?.toString(),
      phoneVerifiedAt: user['phone_verified_at']?.toString(),
      otpExpiresAt: user['otp_expires_at']?.toString(),
      createdAt: user['created_at']?.toString(),
      updatedAt: user['updated_at']?.toString(),
      profileVisible: _toNullableBool(user['profile_visible']),
      phoneVisible: _toNullableBool(user['phone_visible']),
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
    };
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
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
  ];
}
