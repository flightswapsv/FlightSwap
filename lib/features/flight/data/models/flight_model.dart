import 'package:equatable/equatable.dart';

class FlightModel extends Equatable {
  const FlightModel({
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

  String get departureCode => departure.isEmpty ? '---' : departure;
  String get arrivalCode => arrival.isEmpty ? '---' : arrival;
  String get dateLabel => date.isEmpty ? '' : date;
  String get displayReportTime =>
      reportTime?.isNotEmpty == true ? reportTime! : '19:50';
  String get displayLegs => '${legs ?? 10} legs';
  String get displayFlyType => flyType?.isNotEmpty == true ? flyType! : 'TVL';
  String get displayLo => lo?.isNotEmpty == true ? lo! : '19:00';

  factory FlightModel.fromJson(Map<String, dynamic> json) {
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

    return FlightModel(
      id: _toInt(trip['id'] ?? json['id']),
      flightNumber: readString([
        'flight_number',
        'flightNo',
        'number',
        'employee_id',
      ]),
      departure: readString([
        'departure',
        'from',
        'origin',
        'departure_airport',
        'offer_month',
        'published_month',
        'from_month',
      ]),
      arrival: readString([
        'arrival',
        'to',
        'destination',
        'arrival_airport',
        'ask_month',
        'requested_month',
        'to_month',
      ]),
      date: readString([
        'date',
        'flight_date',
        'departure_date',
        'requested_date',
      ]),
      reportTime: readString(['report_time', 'reportTime']),
      legs: _toNullableInt(trip['legs'] ?? json['legs']),
      flyType: readString(['fly_type', 'type']),
      lo: readString(['lo', 'layover']),
      notes: readString(['notes', 'details', 'description']),
    );
  }

  static Map<String, dynamic> _readPrimaryTrip(Map<String, dynamic> json) {
    for (final key in ['trip', 'published_trip', 'requester_trip', 'flight']) {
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
