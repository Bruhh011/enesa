/// Konfigurasi Cloudinary (BUKAN rahasia: cloud name & nama unsigned preset).
/// API Secret TIDAK PERNAH disimpan di aplikasi.
///
/// Isi lewat salah satu cara:
///  1. flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx --dart-define=CLOUDINARY_UPLOAD_PRESET=yyy
///  2. Atau ganti defaultValue di bawah dengan nilai dari dashboard Cloudinary.
class CloudinaryConfig {
  CloudinaryConfig._();

  static const cloudName =
      String.fromEnvironment('CLOUDINARY_CLOUD_NAME', defaultValue: 'r6u2ezsy');
  static const uploadPreset =
      String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET', defaultValue: 'enesa1');
  static const folder = 'enesa/posters';

  static bool get isConfigured =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;
}
