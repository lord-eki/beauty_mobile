extension StringExtensions on String {
  String get capitalised =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';

  String get titleCase => split(' ').map((w) => w.capitalised).join(' ');

  String get normalised => trim().toLowerCase();

  bool get isKenyanPhone {
    final cleaned = replaceAll(RegExp(r'[\s\-()]'), '');
    return RegExp(r'^(\+?254|0)[17]\d{8}$').hasMatch(cleaned);
  }

  bool get isValidEmail =>
      RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(trim());

  String truncate(int maxLength) =>
      length <= maxLength ? this : '${substring(0, maxLength)}…';

  String get humanised => replaceAll(RegExp(r'[_\-]'), ' ').capitalised;
}