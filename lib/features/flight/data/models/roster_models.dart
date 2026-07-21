enum RosterEventType {
  flight,
  report,
  layover,
  release,
  dayoff,
  holiday,
  reserve,
  foa,
}

class RosterEvent {
  final RosterEventType type;
  final String date;

  final String? flightNumber;
  final bool isDhd;
  final String? departureAirport;
  final String? departureTime;
  final String? arrivalAirport;
  final String? arrivalTime;

  final String? location;
  final String? reportTime;
  final String? fromTime;
  final String? toTime;

  const RosterEvent({
    required this.type,
    required this.date,
    this.flightNumber,
    this.isDhd = false,
    this.departureAirport,
    this.departureTime,
    this.arrivalAirport,
    this.arrivalTime,
    this.location,
    this.reportTime,
    this.fromTime,
    this.toTime,
  });
}
