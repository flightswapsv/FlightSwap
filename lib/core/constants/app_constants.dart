class AppConstants {
  static const appName = 'FlightSwap';
  static const baseUrl = 'https://admin.flightswap.co';
  static const reverbKey = '';
  static const reverbHost = 'admin.flightswap.co';
  static const reverbPort = 443;
  static const reverbMessageEvent = 'MessageSent';

  static String resolveAssetUrl(String? path) {
    final raw = path?.trim() ?? '';
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    return raw.startsWith('/') ? '$baseUrl$raw' : '$baseUrl/$raw';
  }
}
