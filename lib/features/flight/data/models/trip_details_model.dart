import 'package:equatable/equatable.dart';

class TripDetailsModel extends Equatable {
  const TripDetailsModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmployeeId,
    required this.flightId,
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.date,
    required this.time,
    required this.duration,
    required this.type,
    required this.airline,
    required this.planeType,
    required this.status,
    required this.role,
    required this.notes,
    required this.email,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String userName;
  final String userEmployeeId;
  final int flightId;
  final String flightNumber;
  final String departure;
  final String arrival;
  final String date;
  final String time;
  final String duration;
  final String type;
  final String airline;
  final String planeType;
  final String status;
  final String role;
  final String notes;
  final String email;
  final String createdAt;

  factory TripDetailsModel.fromJson(Map<String, dynamic> json) {
    final root = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : Map<String, dynamic>.from(json);
    final user = root['user'] is Map
        ? Map<String, dynamic>.from(root['user'] as Map)
        : const <String, dynamic>{};
    final flight = root['flight'] is Map
        ? Map<String, dynamic>.from(root['flight'] as Map)
        : const <String, dynamic>{};

    return TripDetailsModel(
      id: _toInt(root['id']),
      userId: _toInt(user['id']),
      userName: _readString(user['name']),
      userEmployeeId: _readString(user['employee_id']),
      flightId: _toInt(flight['id']),
      flightNumber: _readString(flight['number']),
      departure: _readString(flight['departure']),
      arrival: _readString(flight['arrival']),
      date: _readString(flight['date']),
      time: _readString(flight['time']),
      duration: _readString(flight['duration']),
      type: _readString(flight['type']),
      airline: _readString(flight['airline']),
      planeType: _readString(flight['plane_type']),
      status: _readString(root['status']),
      role: _readString(root['role']),
      notes: _readString(root['notes']),
      email: _readString(user['email']),
      createdAt: _readString(root['created_at']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _readString(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    userName,
    userEmployeeId,
    flightId,
    flightNumber,
    departure,
    arrival,
    date,
    time,
    duration,
    type,
    airline,
    planeType,
    status,
    role,
    notes,
    email,
    createdAt,
  ];
}
