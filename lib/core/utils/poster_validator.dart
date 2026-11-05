import 'dart:typed_data';

/// Validasi poster berdasarkan ISI file (magic bytes), bukan nama/path,
/// sehingga andal di Android (path content://) maupun web (blob:).
/// Format: JPG/JPEG, PNG, WebP. Ukuran maksimal 5 MB.
class PosterValidator {
  PosterValidator._();

  static const maxBytes = 5 * 1024 * 1024;

  /// 'jpg' | 'png' | 'webp', atau null bila bukan gambar yang didukung.
  static String? detectExtension(Uint8List b) {
    if (b.length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return 'jpg';
    }
    if (b.length >= 8 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return 'png';
    }
    if (b.length >= 12 &&
        b[0] == 0x52 && // R
        b[1] == 0x49 && // I
        b[2] == 0x46 && // F
        b[3] == 0x46 && // F
        b[8] == 0x57 && // W
        b[9] == 0x45 && // E
        b[10] == 0x42 && // B
        b[11] == 0x50) {
      // P
      return 'webp';
    }
    return null;
  }

  /// Mengembalikan pesan error, atau null bila valid.
  static String? validate(Uint8List bytes) {
    if (bytes.isEmpty) return 'File poster kosong atau tidak dapat dibaca.';
    if (detectExtension(bytes) == null) {
      return 'Format poster harus JPG, JPEG, PNG, atau WebP.';
    }
    if (bytes.length > maxBytes) return 'Ukuran poster maksimal 5 MB.';
    return null;
  }
}
