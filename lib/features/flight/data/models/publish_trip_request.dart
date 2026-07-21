class PublishTripRequest {
  const PublishTripRequest({
    this.flightNumber = '',
    this.departure = '',
    this.arrival = '',
    this.date = '',
    this.position = 'Captain',
    this.details,
    this.departureDate,
    this.arrivalDate,
    this.imagePath,
    this.reportTime,
    this.legs,
    this.flyType,
    this.offerLo = const [],
    this.askLo = const [],
    this.notes,
    this.swapWindow,
    this.isUrgent = false,
    this.cardId,
    this.willingToFly,
    this.offerType,
    this.askType,
    this.offerDestination,
    this.askDestination,
    this.routeType,
    this.askDates = const [],
    this.askMonths = const [],
    this.layoverFrom,
    this.layoverTo,
    this.excludedTrips = const [],
    this.wantedTrips = const [],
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
  final String? notes;
  final String? swapWindow;
  final bool isUrgent;
  final String? cardId;
  final String? willingToFly;
  final String? offerType;
  final String? askType;
  final String? offerDestination;
  final String? askDestination;
  final String? routeType;
  final List<String> askDates;
  final List<String> askMonths;
  final String? layoverFrom;
  final String? layoverTo;
  final List<String> excludedTrips;
  final List<String> wantedTrips;

  PublishTripRequest copyWith({
    String? flightNumber,
    String? departure,
    String? arrival,
    String? date,
    String? position,
    String? details,
    String? departureDate,
    String? arrivalDate,
    String? imagePath,
    String? reportTime,
    String? legs,
    String? flyType,
    List<String>? offerLo,
    List<String>? askLo,
    String? notes,
    String? swapWindow,
    bool? isUrgent,
    String? cardId,
    String? willingToFly,
    String? offerType,
    String? askType,
    String? offerDestination,
    String? askDestination,
    String? routeType,
    List<String>? askDates,
    List<String>? askMonths,
    String? layoverFrom,
    String? layoverTo,
    List<String>? excludedTrips,
    List<String>? wantedTrips,
  }) {
    return PublishTripRequest(
      flightNumber: flightNumber ?? this.flightNumber,
      departure: departure ?? this.departure,
      arrival: arrival ?? this.arrival,
      date: date ?? this.date,
      position: position ?? this.position,
      details: details ?? this.details,
      departureDate: departureDate ?? this.departureDate,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      imagePath: imagePath ?? this.imagePath,
      reportTime: reportTime ?? this.reportTime,
      legs: legs ?? this.legs,
      flyType: flyType ?? this.flyType,
      offerLo: offerLo ?? this.offerLo,
      askLo: askLo ?? this.askLo,
      notes: notes ?? this.notes,
      swapWindow: swapWindow ?? this.swapWindow,
      isUrgent: isUrgent ?? this.isUrgent,
      cardId: cardId ?? this.cardId,
      willingToFly: willingToFly ?? this.willingToFly,
      offerType: offerType ?? this.offerType,
      askType: askType ?? this.askType,
      offerDestination: offerDestination ?? this.offerDestination,
      askDestination: askDestination ?? this.askDestination,
      routeType: routeType ?? this.routeType,
      askDates: askDates ?? this.askDates,
      askMonths: askMonths ?? this.askMonths,
      layoverFrom: layoverFrom ?? this.layoverFrom,
      layoverTo: layoverTo ?? this.layoverTo,
      excludedTrips: excludedTrips ?? this.excludedTrips,
      wantedTrips: wantedTrips ?? this.wantedTrips,
    );
  }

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
        return {'time': parts[0], 'type': parts[1]};
      }
      return {'time': item, 'type': 'Dom'};
    }).toList();
  }

  String _normalizeType(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();
    if (v.isEmpty) return '';
    if (v.contains('day')) return 'day_off';
    if (v.contains('standby') || v == 'sb' || v == 'reserve') return 'standby';
    if (v.contains('vacation')) return 'vacation';
    if (v.contains('destination') || v.contains('flight')) return 'flight';
    return v.replaceAll(' ', '_');
  }

  Map<String, dynamic> toJson({bool flyTypeAsList = false}) {
    dynamic processedFlyType;
    if (flyType != null && flyType!.trim().isNotEmpty) {
      final types = flyType!
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (flyTypeAsList && types.length > 1) {
        processedFlyType = types;
      } else {
        processedFlyType = flyType!.trim();
      }
    }

    final resolvedOfferDest =
        (offerDestination ?? departure).trim().toUpperCase();
    final resolvedAskDest = (askDestination ?? arrival).trim().toUpperCase();
    final resolvedOfferType = _normalizeType(offerType);
    final resolvedAskType = _normalizeType(askType);

    // Prefer new API shape from updated collection; keep legacy keys too.
    final map = <String, dynamic>{
      if (cardId != null && cardId!.trim().isNotEmpty) 'card_id': cardId!.trim(),
      if (resolvedOfferType.isNotEmpty) 'offer_type': resolvedOfferType,
      if (resolvedAskType.isNotEmpty) 'ask_type': resolvedAskType,
      if (resolvedOfferDest.isNotEmpty) 'offer_destination': resolvedOfferDest,
      if (resolvedAskDest.isNotEmpty) 'ask_destination': resolvedAskDest,
      if (routeType != null && routeType!.trim().isNotEmpty)
        'route_type': routeType!.trim(),
      if (willingToFly != null && willingToFly!.trim().isNotEmpty)
        'willing_to_fly': willingToFly!.trim(),
      if (askDates.isNotEmpty) 'ask_dates': askDates,
      if (askMonths.isNotEmpty) 'ask_months': askMonths,
      if (layoverFrom != null && layoverFrom!.trim().isNotEmpty)
        'layover_from': layoverFrom!.trim(),
      if (layoverTo != null && layoverTo!.trim().isNotEmpty)
        'layover_to': layoverTo!.trim(),
      if (excludedTrips.isNotEmpty) 'excluded_trips': excludedTrips,
      if (wantedTrips.isNotEmpty) 'wanted_trips': wantedTrips,
      // Legacy / still used by older backend pieces
      if (flightNumber.trim().isNotEmpty)
        'flight_number': flightNumber.trim().toUpperCase(),
      if (resolvedOfferDest.isNotEmpty) 'departure': resolvedOfferDest,
      if (resolvedAskDest.isNotEmpty) 'arrival': resolvedAskDest,
      if (date.trim().isNotEmpty) 'date': date.trim(),
      if (position.trim().isNotEmpty) 'position': position.trim(),
      if (departureDate != null && departureDate!.trim().isNotEmpty)
        'departure_date': departureDate!.trim(),
      if (arrivalDate != null && arrivalDate!.trim().isNotEmpty)
        'arrival_date': arrivalDate!.trim(),
      if (details != null && details!.trim().isNotEmpty)
        'details': details!.trim(),
      if (reportTime != null && reportTime!.trim().isNotEmpty)
        'report_time': reportTime!.trim(),
      if (legs != null && legs!.trim().isNotEmpty) 'legs': legs!.trim(),
      if (processedFlyType != null) 'fly_type': processedFlyType,
      if (offerLo.isNotEmpty) 'offer_lo': _parseLoItems(offerLo),
      if (askLo.isNotEmpty) 'ask_lo': _parseLoItems(askLo),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      if (swapWindow != null && swapWindow!.trim().isNotEmpty)
        'swap_window': swapWindow!.trim(),
      if (isUrgent) 'is_urgent': true,
    };

    return map;
  }
}
