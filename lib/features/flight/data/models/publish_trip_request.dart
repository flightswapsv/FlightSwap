class PublishTripRequest {
  const PublishTripRequest({
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.date,
    required this.position,
    this.notes,
    this.departureTime,
    this.arrivalTime,
    this.imagePath,
    this.reportTime,
    this.legs,
    this.flyType,
    this.offerLo = const [],
    this.askLo = const [],
  });

  final String flightNumber;
  final String departure;
  final String arrival;
  final String date;
  final String position;
  final String? notes;
  final String? departureTime;
  final String? arrivalTime;
  final String? imagePath;
  final String? reportTime;
  final String? legs;
  final String? flyType;
  final List<String> offerLo;
  final List<String> askLo;

  bool get hasImage => imagePath != null && imagePath!.trim().isNotEmpty;

  String? get imageFileName {
    final raw = imagePath?.trim() ?? '';
    if (raw.isEmpty) return null;
    final normalized = raw.replaceAll('\\', '/');
    final parts = normalized.split('/');
    return parts.isEmpty ? null : parts.last;
  }

  List<Map<String, dynamic>> _parseLoItems(List<String> loList) {
    return loList.map((item) {
      final parts = item.trim().split(' ');
      if (parts.length >= 2) {
        return {
          'time': parts[0], // "12:00"
          'type': parts[1], // "Dom" or "Inter"
        };
      }
      return {'time': item, 'type': 'Dom'};
    }).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'flight_number': flightNumber.trim().toUpperCase(),
      'departure': departure.trim().toUpperCase(),
      'arrival': arrival.trim().toUpperCase(),
      'date': date.trim(),
      'position': position.trim(),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      if (departureTime != null && departureTime!.trim().isNotEmpty)
        'departure_time': departureTime!.trim(),
      if (arrivalTime != null && arrivalTime!.trim().isNotEmpty)
        'arrival_time': arrivalTime!.trim(),
      if (reportTime != null && reportTime!.trim().isNotEmpty)
        'report_time': reportTime!.trim(),
      if (legs != null && legs!.trim().isNotEmpty) 'legs': legs!.trim(),
      if (flyType != null && flyType!.trim().isNotEmpty)
        'fly_type': flyType!.trim(),
      if (offerLo.isNotEmpty) 'offer_lo': _parseLoItems(offerLo),
      if (askLo.isNotEmpty) 'ask_lo': _parseLoItems(askLo),
    };
  }
}
