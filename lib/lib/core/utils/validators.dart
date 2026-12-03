class Validators {
  Validators._();

  static final RegExp _emailRegex =
      RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  static String? fullName(String? value) {
    final empty = requiredField(value, 'Nama lengkap');
    if (empty != null) return empty;
    if (value!.trim().length < 3) return 'Nama minimal 3 karakter';
    return null;
  }

  static String? email(String? value) {
    final empty = requiredField(value, 'Email');
    if (empty != null) return empty;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi';
    if (value.length < 8) return 'Password minimal 8 karakter';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Konfirmasi password wajib diisi';
    if (value != original) return 'Konfirmasi password tidak sama';
    return null;
  }

  static String? url(String? value) {
    final empty = requiredField(value, 'Link pendaftaran');
    if (empty != null) return empty;
    final uri = Uri.tryParse(value!.trim());
    final ok = uri != null &&
        uri.host.contains('.') &&
        (uri.scheme == 'http' || uri.scheme == 'https');
    return ok ? null : 'Masukkan tautan lengkap (diawali http:// atau https://)';
  }

  static String? quota(String? value) {
    final empty = requiredField(value, 'Kuota');
    if (empty != null) return empty;
    final n = int.tryParse(value!.trim());
    if (n == null || n < 1) return 'Kuota harus berupa angka minimal 1';
    return null;
  }
}
