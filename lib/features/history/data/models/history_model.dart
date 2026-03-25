import 'package:equatable/equatable.dart';

class HistoryModel extends Equatable {
  const HistoryModel({
    required this.id,
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.date,
    this.reportTime,
    this.legs,
    this.flyType,
    this.lo,
    this.notes,
  });

  final int id;
  final String flightNumber;
  final String departure;
  final String arrival;
  final String date;
  final String? reportTime;
  final int? legs;
  final String? flyType;
  final String? lo;
  final String? notes;

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    final trip = _readPrimaryTrip(json);

    String readString(List<String> keys) {
      for (final key in keys) {
        final value = trip[key] ?? json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return HistoryModel(
      id: _toInt(trip['id'] ?? json['id'] ?? json['swap_id']),
      flightNumber: readString(['flight_number', 'flightNo', 'number']),
      departure: readString([
        'departure',
        'from',
        'origin',
        'departure_airport',
      ]),
      arrival: readString(['arrival', 'to', 'destination', 'arrival_airport']),
      date: readString(['date', 'flight_date', 'departure_date']),
      reportTime: readString(['report_time', 'reportTime']),
      legs: _toNullableInt(trip['legs'] ?? json['legs']),
      flyType: readString(['fly_type', 'type']),
      lo: readString(['lo', 'layover']),
      notes: readString(['notes', 'details', 'description', 'message']),
    );
  }

  static Map<String, dynamic> _readPrimaryTrip(Map<String, dynamic> json) {
    for (final key in ['published_trip', 'trip', 'requester_trip', 'flight']) {
      final value = json[key];
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }
    return json;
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

  @override
  List<Object?> get props => [
    id,
    flightNumber,
    departure,
    arrival,
    date,
    reportTime,
    legs,
    flyType,
    lo,
    notes,
  ];
}
