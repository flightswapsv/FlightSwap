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
    required this.departureDate,
    required this.arrivalDate,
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
    required this.legs,
    required this.flyType,
    required this.reportTime,
    required this.offerLo,
    required this.askLo,
    required this.details,
    required this.imageUrl,
  });

  final int id;
  final int userId;
  final String userName;
  final String userEmployeeId;
  final int flightId;
  final String flightNumber;
  final String departure;
  final String arrival;
  final String departureDate;
  final String arrivalDate;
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
  final int? legs;
  final String flyType;
  final String reportTime;
  final List<Map<String, dynamic>> offerLo;
  final List<Map<String, dynamic>> askLo;
  final String details;
  final String imageUrl;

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

    String pickString(List<dynamic> values) {
      for (final v in values) {
        final s = v?.toString().trim() ?? '';
        if (s.isNotEmpty) return s;
      }
      return '';
    }

    return TripDetailsModel(
      id: _toInt(root['id']),
      userId: _toInt(user['id']),
      userName: _readString(user['name']),
      userEmployeeId: _readString(user['employee_id']),
      flightId: _toInt(flight['id']),
      flightNumber: pickString([root['flight_number'], flight['number'], root['card_id']]),
      departure: pickString([
        root['offer_destination'],
        root['departure'],
        flight['departure'],
      ]),
      arrival: pickString([
        root['ask_destination'],
        root['arrival'],
        flight['arrival'],
      ]),
      departureDate: pickString([root['departure_date'], flight['departure_date']]),
      arrivalDate: pickString([root['arrival_date'], flight['arrival_date']]),
      date: pickString([flight['date'], root['date'], root['willing_to_fly']]),
      time: _readString(flight['time']),
      duration: pickString([
        root['layover_from'],
        root['layover_to'],
        flight['duration'],
      ]),
      type: pickString([root['offer_type'], root['ask_type'], flight['type']]),
      airline: _readString(flight['airline']),
      planeType: _readString(flight['plane_type']),
      status: _readString(root['status']),
      role: _readString(root['role']),
      notes: _readString(root['notes']),
      email: _readString(user['email']),
      createdAt: _readString(root['created_at']),
      legs: _toNullableInt(root['legs']),
      flyType: pickString([root['fly_type'], root['route_type']]),
      reportTime: pickString([root['report_time'], root['layover_from']]),
      offerLo: _parseLoList(root['offer_lo']),
      askLo: _parseLoList(root['ask_lo']),
      details: _readString(root['details']),
      imageUrl: pickString([root['image_url'], root['image_path']]),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static String _readString(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  static List<Map<String, dynamic>> _parseLoList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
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
    departureDate,
    arrivalDate,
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
    legs,
    flyType,
    reportTime,
    offerLo,
    askLo,
    details,
    imageUrl,
  ];
}
