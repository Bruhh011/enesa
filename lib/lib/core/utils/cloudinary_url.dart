/// Transformasi Cloudinary berbasis URL (f_auto, q_auto, resize).
/// URL non-Cloudinary dikembalikan apa adanya.
class CloudinaryUrl {
  CloudinaryUrl._();

  static String optimize(String url, {int? width}) {
    if (!url.contains('res.cloudinary.com') || !url.contains('/upload/')) {
      return url;
    }
    final t = StringBuffer('f_auto,q_auto');
    if (width != null) t.write(',w_$width,c_limit');
    return url.replaceFirst('/upload/', '/upload/$t/');
  }

  /// Avatar persegi (crop ke tengah/wajah) untuk gambar Cloudinary.
  static String avatar(String url, {int size = 256}) {
    if (!url.contains('res.cloudinary.com') || !url.contains('/upload/')) {
      return url;
    }
    return url.replaceFirst(
        '/upload/', '/upload/f_auto,q_auto,w_$size,h_$size,c_fill,g_auto/');
  }
}
