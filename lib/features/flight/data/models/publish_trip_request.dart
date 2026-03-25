class PublishTripRequest {
  const PublishTripRequest({
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.date,
    required this.position,
    this.notes,
    this.expiresAt,
    this.imagePath,
  });

  final String flightNumber;
  final String departure;
  final String arrival;
  final String date;
  final String position;
  final String? notes;
  final String? expiresAt;
  final String? imagePath;

  bool get hasImage => imagePath != null && imagePath!.trim().isNotEmpty;

  String? get imageFileName {
    final raw = imagePath?.trim() ?? '';
    if (raw.isEmpty) return null;
    final normalized = raw.replaceAll('\\', '/');
    final parts = normalized.split('/');
    return parts.isEmpty ? null : parts.last;
  }

  Map<String, dynamic> toJson() {
    return {
      'flight_number': flightNumber.trim().toUpperCase(),
      'departure': departure.trim().toUpperCase(),
      'arrival': arrival.trim().toUpperCase(),
      'date': date.trim(),
      'position': position.trim(),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      if (expiresAt != null && expiresAt!.trim().isNotEmpty)
        'expires_at': expiresAt!.trim(),
    };
  }
}
