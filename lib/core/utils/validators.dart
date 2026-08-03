
class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required.';
    final regex = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    if (!value.contains(RegExp(r'[A-Z]'))) return 'Include at least one uppercase letter.';
    if (!value.contains(RegExp(r'[0-9]'))) return 'Include at least one number.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password.';
    if (value != password) return 'Passwords do not match.';
    return null;
  }

  /// Kenyan phone numbers: 07xx xxx xxx or +2547xx xxx xxx
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required.';
    final cleaned = value.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    final regex = RegExp(r'^(\+?254|0)[17]\d{8}$');
    if (!regex.hasMatch(cleaned)) return 'Enter a valid Kenyan phone number.';
    return null;
  }

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required.';
    return null;
  }

  static String? minLength(String? value, int min, {String fieldName = 'Field'}) {
    if (value == null || value.trim().length < min) {
      return '$fieldName must be at least $min characters.';
    }
    return null;
  }

  static String? maxLength(String? value, int max, {String fieldName = 'Field'}) {
    if (value != null && value.trim().length > max) {
      return '$fieldName must be at most $max characters.';
    }
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required.';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0) return 'Enter a valid price.';
    return null;
  }

  static String? url(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional field
    final regex = RegExp(r'^https?:\/\/.+\..+');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid URL (starting with http/https).';
    return null;
  }

  static String? instagram(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final handle = value.trim().replaceFirst('@', '');
    final regex = RegExp(r'^[\w.]{1,30}$');
    if (!regex.hasMatch(handle)) return 'Enter a valid Instagram username.';
    return null;
  }
}