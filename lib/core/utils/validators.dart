import 'dart:ui';

class Validators {
  static String? requiredField(String? value) =>
      value == null || value.trim().isEmpty
      ? _systemLanguageCode() == 'ar'
            ? 'حقل مطلوب'
            : 'Required field'
      : null;

  static String _systemLanguageCode() {
    return PlatformDispatcher.instance.locale.languageCode.toLowerCase();
  }
}
