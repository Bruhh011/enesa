import 'package:url_launcher/url_launcher.dart';

class UrlOpener {
  UrlOpener._();

  /// Membuka tautan http/https di aplikasi eksternal. Mengembalikan false
  /// bila URL tidak valid atau gagal dibuka.
  static Future<bool> open(String raw) async {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null ||
        uri.host.isEmpty ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
