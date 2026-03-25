class Validators {
  static String? requiredField(String? value) =>
      value == null || value.trim().isEmpty ? 'Required field' : null;
}
