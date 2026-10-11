import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


class ExternalLinks {
  const ExternalLinks._();

  static String _digits(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith('0')) d = '254${d.substring(1)}';
    if ((d.startsWith('7') || d.startsWith('1')) && d.length == 9) d = '254$d';
    return d;
  }

  static Future<void> whatsApp(BuildContext context, String number,
      {String? message}) {
    final uri = Uri.https('wa.me', '/${_digits(number)}',
        message == null ? null : {'text': message});
    return _open(context, uri, 'WhatsApp');
  }

  /// Accepts "@handle", "handle" or a full instagram.com URL.
  static Future<void> instagram(BuildContext context, String handleOrUrl) {
    final v = handleOrUrl.trim();
    final uri = v.startsWith('http')
        ? Uri.parse(v)
        : Uri.https('instagram.com', '/${v.replaceFirst('@', '')}');
    return _open(context, uri, 'Instagram');
  }

  static Future<void> website(BuildContext context, String url) {
    final v = url.trim();
    return _open(
        context, Uri.parse(v.startsWith('http') ? v : 'https://$v'), 'the website');
  }

  static Future<void> call(BuildContext context, String number) =>
      _open(context, Uri(scheme: 'tel', path: number.trim()), 'the phone app');

  static Future<void> _open(BuildContext context, Uri uri, String what) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $what')),
      );
    }
  }
}