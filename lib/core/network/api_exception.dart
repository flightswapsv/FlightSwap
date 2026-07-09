import 'dart:io';

import 'package:dio/dio.dart';

import '../localization/app_localizations.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

String errorMessageFrom(dynamic error, {String? fallback}) {
  final currentLanguageCode = AppLocalizations.currentLanguageCode;
  final resolvedFallback =
      fallback ?? AppLocalizations.trCurrent('genericError');
  final isArabic = currentLanguageCode == 'ar';

  if (error is ApiException) {
    return _normalizeApiMessage(
      error.message,
      isArabic: isArabic,
      fallback: resolvedFallback,
    );
  }

  if (error is DioException) {
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final errors = data['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            final first = value.first?.toString() ?? '';
            if (first.trim().isNotEmpty) {
              return _normalizeApiMessage(
                first,
                isArabic: isArabic,
                fallback: resolvedFallback,
              );
            }
          }
          final text = value?.toString() ?? '';
          if (text.trim().isNotEmpty) {
            return _normalizeApiMessage(
              text,
              isArabic: isArabic,
              fallback: resolvedFallback,
            );
          }
        }
      }

      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return _normalizeApiMessage(
          message.toString(),
          isArabic: isArabic,
          fallback: resolvedFallback,
        );
      }
    }
    return _dioFriendlyMessage(
      error,
      isArabic: isArabic,
      fallback: resolvedFallback,
    );
  }

  final text = error?.toString() ?? resolvedFallback;
  if (text.trim().isEmpty) return resolvedFallback;
  if (text.toLowerCase().contains('dioexception')) return resolvedFallback;
  return _normalizeApiMessage(
    text,
    isArabic: isArabic,
    fallback: resolvedFallback,
  );
}

String _normalizeApiMessage(
  String message, {
  required bool isArabic,
  required String fallback,
}) {
  final trimmed = message.trim();
  if (trimmed.isEmpty) return fallback;

  final normalized = trimmed.toLowerCase();
  if (normalized.contains('dioexception')) return fallback;

  if (normalized.contains('socketexception') ||
      normalized.contains('connection') && normalized.contains('failed')) {
    return AppLocalizations.trCurrent('networkNoInternetFriendly');
  }

  if (normalized.startsWith('validation.min') ||
      normalized.contains('validation.min.string') ||
      normalized.contains('must be at least')) {
    return isArabic
        ? 'كلمة المرور يجب ألا تقل عن 8 أحرف'
        : 'Password must be at least 8 characters';
  }

  if (normalized == 'validation.required' ||
      normalized.startsWith('validation.required')) {
    return isArabic
        ? 'يرجى إكمال الحقول المطلوبة'
        : 'Please fill required fields';
  }

  return trimmed;
}

String _dioFriendlyMessage(
  DioException error, {
  required bool isArabic,
  required String fallback,
}) {
  String messageForStatus(int code) {
    if (code == 400 || code == 422) {
      return AppLocalizations.trCurrent('invalidInputFriendly');
    }
    if (code == 401) {
      return AppLocalizations.trCurrent('sessionExpiredFriendly');
    }
    if (code == 403) {
      return AppLocalizations.trCurrent('actionNotAllowedFriendly');
    }
    if (code == 404) {
      return AppLocalizations.trCurrent('resourceNotFoundFriendly');
    }
    if (code == 409) {
      return AppLocalizations.trCurrent('actionTryAgainFriendly');
    }
    if (code == 429) {
      return AppLocalizations.trCurrent('tooManyRequestsFriendly');
    }
    if (code >= 500) {
      return AppLocalizations.trCurrent('serverErrorFriendly');
    }
    return fallback;
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return AppLocalizations.trCurrent('requestTimedOutFriendly');

    case DioExceptionType.connectionError:
      return AppLocalizations.trCurrent('networkNoInternetFriendly');

    case DioExceptionType.badCertificate:
      return AppLocalizations.trCurrent('secureConnectionFailedFriendly');

    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      if (statusCode != null) return messageForStatus(statusCode);
      return fallback;

    case DioExceptionType.cancel:
      return AppLocalizations.trCurrent('requestCancelledFriendly');

    case DioExceptionType.unknown:
      final root = error.error;
      if (root is SocketException ||
          root?.toString().toLowerCase().contains('socket') == true) {
        return AppLocalizations.trCurrent('networkNoInternetFriendly');
      }
      return fallback;
  }
}
