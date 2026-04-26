class PublishTripRequest {
  const PublishTripRequest({
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.date,
    required this.position,
    this.details,
    this.departureDate,
    this.arrivalDate,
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
  final String? details;
  final String? departureDate;
  final String? arrivalDate;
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
          'time': parts[0],
          'type': parts[1],
        };
      }
      return {'time': item, 'type': 'Dom'};
    }).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      if (flightNumber.trim().isNotEmpty)
        'flight_number': flightNumber.trim().toUpperCase(),
      'departure': departure.trim().toUpperCase(),
      'arrival': arrival.trim().toUpperCase(),
      'date': date.trim(),
      'position': position.trim(),
      if (departureDate != null && departureDate!.trim().isNotEmpty)
        'departure_date': departureDate!.trim(),
      if (arrivalDate != null && arrivalDate!.trim().isNotEmpty)
        'arrival_date': arrivalDate!.trim(),
      if (details != null && details!.trim().isNotEmpty)
        'details': details!.trim(),
      if (reportTime != null && reportTime!.trim().isNotEmpty)
        'report_time': reportTime!.trim(),
      if (imagePath != null && imagePath!.trim().isNotEmpty)
        'image_path': imagePath!.trim(),
      if (legs != null && legs!.trim().isNotEmpty) 'legs': legs!.trim(),
      if (flyType != null && flyType!.trim().isNotEmpty)
        'fly_type': flyType!.trim(),
      if (offerLo.isNotEmpty) 'offer_lo': _parseLoItems(offerLo),
      if (askLo.isNotEmpty) 'ask_lo': _parseLoItems(askLo),
    };
  }
}
