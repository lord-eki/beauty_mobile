import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String kes(double amount) {
    return NumberFormat.currency(
      locale: 'en_KE',
      symbol: 'KSh ',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  static String kesRange(double min, double max) {
    if (min == max) return kes(min);
    return '${kes(min)} – ${kes(max)}';
  }

  static String date(DateTime dt) =>
      DateFormat('EEE, d MMM yyyy').format(dt);           // Mon, 17 Apr 2026

  static String shortDate(DateTime dt) =>
      DateFormat('d MMM').format(dt);                     // 17 Apr

  static String time(DateTime dt) =>
      DateFormat('h:mm a').format(dt);                    // 9:30 AM

  static String dateTime(DateTime dt) =>
      DateFormat('d MMM yyyy · h:mm a').format(dt);       // 17 Apr 2026 · 9:30 AM

  static String dayOfWeek(int dayIndex) =>
      DateFormat('EEEE').format(                           // Monday
        DateTime(2024, 1, dayIndex == 0 ? 7 : dayIndex),
      );

  /// Relative time — "2 hours ago", "Just now", etc.
  static String relative(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60)  return 'Just now';
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)    return '${diff.inHours}h ago';
    if (diff.inDays < 7)      return '${diff.inDays}d ago';
    return shortDate(dt);
  }

  static String duration(int minutes) {
    if (minutes < 60) return '${minutes}min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}min';
  }

  static String rating(double rating) =>
      rating.toStringAsFixed(rating % 1 == 0 ? 0 : 1);   // 4.5 or 4

  static String normaliseKenyanPhone(String phone) {
    final cleaned = phone.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.startsWith('+254')) return cleaned;
    if (cleaned.startsWith('254'))  return '+$cleaned';
    if (cleaned.startsWith('0'))    return '+254${cleaned.substring(1)}';
    return '+254$cleaned';
  }

  static String fileSize(int bytes) {
    if (bytes < 1024)       return '$bytes B';
    if (bytes < 1048576)    return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }
}