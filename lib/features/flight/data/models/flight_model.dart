import 'dart:convert';

import 'package:equatable/equatable.dart';

class FlightModel extends Equatable {
  const FlightModel({
    required this.id,
    required this.publishedTripId,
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
  final int publishedTripId;
  final String flightNumber;
  final String departure;
  final String arrival;
  final String date;
  final String? reportTime;
  final int? legs;
  final String? flyType;
  final String? lo;
  final String? notes;

  String get departureCode => _normalizeAirportCode(departure, fallback: '---');
  String get arrivalCode => _normalizeAirportCode(arrival, fallback: 'OFF');
  String get dateLabel => date.isEmpty ? '' : date;
  int get effectiveTripId => publishedTripId == 0 ? id : publishedTripId;

  Map<String, String> get _parsedNotes => _parseNotesString(notes ?? '');

  String get displayReportTime {
    if (reportTime?.isNotEmpty == true) return reportTime!;
    return _parsedNotes['reportTime'] ?? '';
  }

  String get displayLegs {
    if (legs != null) return '$legs legs';
    final parsed = _parsedNotes['legs'];
    if (parsed != null && parsed.isNotEmpty) return '$parsed legs';
    return '';
  }

  String get displayFlyType {
    if (flyType?.isNotEmpty == true) return flyType!;
    return _parsedNotes['flyType'] ?? '';
  }

  List<String> get offerLoList {
    if (lo?.isNotEmpty == true) return [lo!];
    final parsed = _parsedNotes['offerLo'];
    if (parsed != null && parsed.isNotEmpty) return [parsed];
    return [];
  }

  List<String> get askLoList {
    final parsed = _parsedNotes['askLo'];
    if (parsed != null && parsed.isNotEmpty) return [parsed];
    return [];
  }

  String get displayLo => offerLoList.isNotEmpty ? offerLoList.first : '';

  static Map<String, String> _parseNotesString(String raw) {
    final result = <String, String>{};
    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.toLowerCase().startsWith('report time:')) {
        result['reportTime'] = trimmed.substring('report time:'.length).trim();
      } else if (trimmed.toLowerCase().startsWith('legs:')) {
        result['legs'] = trimmed.substring('legs:'.length).trim();
      } else if (trimmed.toLowerCase().startsWith('fly type:')) {
        result['flyType'] = trimmed.substring('fly type:'.length).trim();
      } else if (trimmed.toLowerCase().startsWith('offer lo:')) {
        result['offerLo'] = trimmed.substring('offer lo:'.length).trim();
      } else if (trimmed.toLowerCase().startsWith('ask lo:')) {
        result['askLo'] = trimmed.substring('ask lo:'.length).trim();
      }
    }
    return result;
  }

  factory FlightModel.fromJson(Map<String, dynamic> json) {
    final trip = _readPrimaryTrip(json);
    final rowId = _toInt(
      json['id'] ??
          json['swap_id'] ??
          json['request_id'] ??
          json['history_id'] ??
          json['trip_id'] ??
          json['published_trip_id'],
    );
    final publishedTripId = _extractPublishedTripId(json, fallback: rowId);

    String readString(List<String> keys) {
      for (final key in keys) {
        final value = trip[key] ?? json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    final resolvedDate = readString([
      'date',
      'flight_date',
      'departure_date',
      'requested_date',
      'offer_date',
      'ask_date',
      'from_date',
      'to_date',
      'trip_date',
      'travel_date',
    ]);

    return FlightModel(
      id: rowId == 0 ? publishedTripId : rowId,
      publishedTripId: publishedTripId,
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
      date: resolvedDate.isNotEmpty
          ? resolvedDate
          : _findFirstString(json, const [
              'date',
              'flight_date',
              'departure_date',
              'requested_date',
              'offer_date',
              'ask_date',
              'from_date',
              'to_date',
              'trip_date',
              'travel_date',
            ]),
      reportTime: readString(['report_time', 'reportTime']),
      legs: _toNullableInt(trip['legs'] ?? json['legs']),
      flyType: readString(['fly_type', 'type']),
      lo: readString(['lo', 'layover']),
      notes: readString(['notes', 'details', 'description']),
    );
  }

  static Map<String, dynamic> _readPrimaryTrip(Map<String, dynamic> json) {
    Map<String, dynamic> current = Map<String, dynamic>.from(json);

    for (var depth = 0; depth < 6; depth++) {
      if (_looksLikeTrip(current)) {
        return current;
      }

      Map<String, dynamic>? next;
      for (final key in const [
        'trip',
        'published_trip',
        'requester_trip',
        'flight',
        'trip_data',
        'publishedTrip',
        'requesterTrip',
      ]) {
        final candidate = _asMap(current[key]);
        if (candidate != null && candidate.isNotEmpty) {
          next = candidate;
          break;
        }
      }

      if (next == null) break;
      current = next;
    }

    return current;
  }

  static int _extractPublishedTripId(
    Map<String, dynamic> json, {
    required int fallback,
  }) {
    final direct = _firstNonZero([
      json['published_trip_id'],
      json['user_trip_id'],
      json['trip_id'],
    ]);
    if (direct != 0) return direct;

    final nestedSpecific = _findFirstInt(json, const [
      'published_trip_id',
      'user_trip_id',
      'trip_id',
    ]);
    if (nestedSpecific != 0) return nestedSpecific;

    for (final key in const [
      'published_trip',
      'trip',
      'requester_trip',
      'publishedTrip',
      'requesterTrip',
      'trip_data',
    ]) {
      final candidate = _asMap(json[key]);
      if (candidate == null || candidate.isEmpty) continue;

      final nested = _firstNonZero([
        candidate['id'],
        candidate['trip_id'],
        candidate['published_trip_id'],
        candidate['user_trip_id'],
      ]);
      if (nested != 0) return nested;
    }

    if (_looksLikeTrip(json)) {
      final rootTripId = _firstNonZero([
        json['id'],
        json['trip_id'],
        json['published_trip_id'],
        json['user_trip_id'],
      ]);
      if (rootTripId != 0) return rootTripId;
    }

    return fallback;
  }

  static bool _looksLikeTrip(Map<String, dynamic> value) {
    const tripKeys = <String>{
      'flight_number',
      'departure',
      'arrival',
      'date',
      'flight_date',
      'departure_airport',
      'arrival_airport',
      'from_month',
      'to_month',
      'offer_month',
      'ask_month',
      'requested_month',
      'employee_id',
    };

    for (final key in tripKeys) {
      if (value.containsKey(key)) return true;
    }
    return false;
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String) {
      final raw = value.trim();
      if (raw.startsWith('{') || raw.startsWith('[')) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) return Map<String, dynamic>.from(decoded);
        } catch (_) {}
      }
    }
    return null;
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

  static int _firstNonZero(List<dynamic> values) {
    for (final value in values) {
      final parsed = _toInt(value);
      if (parsed != 0) return parsed;
    }
    return 0;
  }

  static String _normalizeAirportCode(
    String value, {
    required String fallback,
  }) {
    final normalized = value.trim().toUpperCase();
    if (normalized.isEmpty) return fallback;
    if ({'OFF', 'OFF DAY', 'DAY OFF', 'OFFDAY'}.contains(normalized)) {
      return 'OFF';
    }
    return normalized;
  }

  static String _findFirstString(
    dynamic node,
    List<String> keys, {
    int depth = 0,
  }) {
    if (node == null || depth > 8) return '';

    if (node is Map) {
      final map = Map<String, dynamic>.from(node);

      for (final key in keys) {
        final value = map[key];
        final text = value?.toString().trim() ?? '';
        if (text.isNotEmpty) return text;
      }

      for (final value in map.values) {
        final nested = _findFirstString(value, keys, depth: depth + 1);
        if (nested.isNotEmpty) return nested;
      }
    }

    if (node is List) {
      for (final value in node) {
        final nested = _findFirstString(value, keys, depth: depth + 1);
        if (nested.isNotEmpty) return nested;
      }
    }

    return '';
  }

  static int _findFirstInt(dynamic node, List<String> keys, {int depth = 0}) {
    if (node == null || depth > 8) return 0;

    if (node is Map) {
      final map = Map<String, dynamic>.from(node);

      for (final key in keys) {
        final parsed = _toInt(map[key]);
        if (parsed != 0) return parsed;
      }

      for (final value in map.values) {
        final nested = _findFirstInt(value, keys, depth: depth + 1);
        if (nested != 0) return nested;
      }
    }

    if (node is List) {
      for (final value in node) {
        final nested = _findFirstInt(value, keys, depth: depth + 1);
        if (nested != 0) return nested;
      }
    }

    return 0;
  }

  @override
  List<Object?> get props => [
    id,
    publishedTripId,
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
