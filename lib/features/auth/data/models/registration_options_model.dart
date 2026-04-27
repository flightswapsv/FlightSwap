import '../../../../core/network/response_parser.dart';

class RegistrationOption {
  const RegistrationOption({required this.id, required this.label});

  final int id;
  final String label;
}

class RegistrationOptionsData {
  const RegistrationOptionsData({
    this.airlines = const [],
    this.positions = const [],
    this.planeTypes = const [],
    this.airports = const [],
  });

  final List<RegistrationOption> airlines;
  final List<RegistrationOption> positions;
  final List<RegistrationOption> planeTypes;
  final List<RegistrationOption> airports;

  factory RegistrationOptionsData.fromJson(Map<String, dynamic> json) {
    final data = ResponseParser.dataMap(json);

    return RegistrationOptionsData(
      airlines: _parseOptions(
        data['airlines'],
        (item) => _formatAirlineLabel(item),
      ),
      positions: _parseOptions(
        data['positions'],
        (item) => ResponseParser.string(item['name']),
      ),
      planeTypes: _parseOptions(
        data['plane_types'],
        (item) => _formatPlaneTypeLabel(item),
      ),
      airports: _parseOptions(
        data['airports'],
        (item) => _formatAirportLabel(item),
      ),
    );
  }

  RegistrationOptionsData mergeWith(RegistrationOptionsData next) {
    return RegistrationOptionsData(
      airlines: next.airlines.isEmpty ? airlines : next.airlines,
      positions: next.positions.isEmpty ? positions : next.positions,
      planeTypes: next.planeTypes.isEmpty ? planeTypes : next.planeTypes,
      airports: next.airports.isEmpty ? airports : next.airports,
    );
  }

  static List<RegistrationOption> _parseOptions(
    dynamic raw,
    String Function(Map<String, dynamic> item) labelBuilder,
  ) {
    return ResponseParser.asMapList(raw)
        .map(
          (item) => RegistrationOption(
            id: ResponseParser.toInt(item['id']),
            label: labelBuilder(item),
          ),
        )
        .where((item) => item.id > 0 && item.label.isNotEmpty)
        .toList();
  }

  static String _formatAirlineLabel(Map<String, dynamic> item) {
    final name = ResponseParser.string(item['name']);
    if (name.isNotEmpty) return name;
    return ResponseParser.string(item['code'])
        .ifEmpty(() => ResponseParser.string(item['iata_code']));
  }

  static String _formatPlaneTypeLabel(Map<String, dynamic> item) {
    final name = ResponseParser.string(item['name']);
    if (name.isNotEmpty) return name;
    return ResponseParser.string(item['code']);
  }

  static String _formatAirportLabel(Map<String, dynamic> item) {
    return ResponseParser.string(item['iata_code']);
  }
}

extension on String {
  String ifEmpty(String Function() other) => isEmpty ? other() : this;
}
