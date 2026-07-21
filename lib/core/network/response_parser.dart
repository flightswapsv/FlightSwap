import 'dart:convert';

class ResponseParser {
  static Map<String, dynamic> asMap(dynamic value) {
    final normalized = _decodeJsonIfString(value);
    if (normalized is Map<String, dynamic>) return normalized;
    if (normalized is Map) return Map<String, dynamic>.from(normalized);
    return <String, dynamic>{};
  }

  static List<Map<String, dynamic>> asMapList(dynamic value) {
    final normalized = _decodeJsonIfString(value);
    if (normalized is List) {
      return normalized
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const [];
  }

  static Map<String, dynamic> dataMap(
    dynamic raw, {
    List<String> preferredKeys = const ['data', 'user', 'item', 'conversation'],
  }) {
    final directMap = asMap(raw);

    for (final key in preferredKeys) {
      final nested = directMap[key];
      if (nested is Map) {
        return Map<String, dynamic>.from(nested);
      }
    }

    final data = directMap['data'];
    if (data is Map) {
      final dataMap = Map<String, dynamic>.from(data);
      for (final key in preferredKeys) {
        final nested = dataMap[key];
        if (nested is Map) {
          return Map<String, dynamic>.from(nested);
        }
      }
      return dataMap;
    }

    return directMap;
  }

  static List<Map<String, dynamic>> dataList(
    dynamic raw, {
    List<String> preferredKeys = const [
      'data',
      'items',
      'messages',
      'conversations',
      'reports',
      'favorite',
      'swaps',
      'results',
      'result',
      'rows',
      'notifications',
      'items_flight',
    ],
  }) {
    final directList = asMapList(raw);
    if (directList.isNotEmpty) return directList;

    final root = asMap(raw);

    for (final key in preferredKeys) {
      final list = asMapList(root[key]);
      if (list.isNotEmpty) return list;
    }

    final data = root['data'];
    final dataMap = asMap(data);
    if (dataMap.isNotEmpty) {
      for (final key in preferredKeys) {
        final list = asMapList(dataMap[key]);
        if (list.isNotEmpty) return list;
      }
    }

    for (final value in root.values) {
      final list = asMapList(value);
      if (list.isNotEmpty) return list;

      final nestedMap = asMap(value);
      if (nestedMap.isEmpty) continue;

      for (final nestedValue in nestedMap.values) {
        final nestedList = asMapList(nestedValue);
        if (nestedList.isNotEmpty) return nestedList;
      }
    }

    return const [];
  }

  static String message(dynamic raw, {String fallback = ''}) {
    final map = asMap(raw);
    final direct = map['message'];
    if (direct != null && direct.toString().trim().isNotEmpty) {
      return direct.toString();
    }

    final data = asMap(map['data']);
    final nested = data['message'];
    if (nested != null && nested.toString().trim().isNotEmpty) {
      return nested.toString();
    }

    return fallback;
  }

  static int toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static bool toBool(dynamic value, {bool fallback = false}) {
    if (value is bool) return value;
    final normalized = value?.toString().trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return fallback;
    if (<String>{'true', '1', 'yes', 'read', 'active'}.contains(normalized)) {
      return true;
    }
    if (<String>{
      'false',
      '0',
      'no',
      'unread',
      'inactive',
    }.contains(normalized)) {
      return false;
    }
    return fallback;
  }

  static String string(dynamic value, {String fallback = ''}) {
    final text = value?.toString() ?? '';
    return text.trim().isEmpty ? fallback : text;
  }

  static DateTime? toDateTime(dynamic value) {
    final text = value?.toString();
    if (text == null || text.trim().isEmpty) return null;
    return DateTime.tryParse(text);
  }


  static (int, int) extractPagination(dynamic raw) {
    final root = asMap(raw);
    final candidates = [
      root,
      asMap(root['data']),
      asMap(root['meta']),
      asMap(root['pagination']),
      asMap(asMap(root['data'])['pagination']),
      asMap(asMap(root['data'])['meta']),
    ];
    for (final candidate in candidates) {
      final current = toInt(
        candidate['current_page'] ?? candidate['currentPage'],
      );
      final last = toInt(
        candidate['last_page'] ??
            candidate['lastPage'] ??
            candidate['total_pages'] ??
            candidate['pageCount'],
      );
      if (current > 0 && last > 0) return (current, last);
    }
    return (1, 1);
  }

  /// Total items when API provides it (`total` / `total_count` / …).
  static int extractTotal(dynamic raw, {int fallback = 0}) {
    final root = asMap(raw);
    final candidates = [
      root,
      asMap(root['data']),
      asMap(root['meta']),
      asMap(root['pagination']),
      asMap(asMap(root['data'])['pagination']),
      asMap(asMap(root['data'])['meta']),
    ];
    for (final candidate in candidates) {
      final total = toInt(
        candidate['total'] ??
            candidate['total_count'] ??
            candidate['totalCount'] ??
            candidate['count'],
      );
      if (total > 0) return total;
    }
    return fallback;
  }

  static dynamic _decodeJsonIfString(dynamic value) {
    if (value is! String) return value;

    final text = value.trim();
    if (text.isEmpty) return value;

    final startsLikeJson =
        text.startsWith('{') || text.startsWith('[') || text.startsWith('"');
    if (!startsLikeJson) return value;

    try {
      return jsonDecode(text);
    } catch (_) {
      return value;
    }
  }
}
