class FirestorePaths {
  FirestorePaths._();
  static const users = 'users';
  static const events = 'events';
  static const categories = 'categories';
  static const wishlists = 'wishlists';
  static const wishlistItems = 'items';
}

class EventStatus {
  EventStatus._();
  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';

  /// Status turunan untuk event approved yang sudah lewat masa.
  /// Nilai ini HANYA dipakai untuk tampilan dan tidak pernah ditulis ke
  /// Firestore; status tersimpan tetap [approved].
  static const ended = 'ended';
}

class UserRole {
  UserRole._();
  static const user = 'user';
  static const organizer = 'organizer';
  static const admin = 'admin';
}

class AppLimits {
  AppLimits._();

  /// Jumlah pengajuan berstatus pending yang boleh dimiliki sekaligus oleh
  /// mahasiswa umum. Penyelenggara & admin tidak dibatasi.
  static const maxPendingForStudent = 2;
}

class AppStrings {
  AppStrings._();
  static const appName = 'E-NESA';
  static const tagline = 'Discover Your Campus Activities';
}

class CategoryIds {
  CategoryIds._();

  /// Kategori "Lainnya". ID tetap 'organisasi' (nama lama) agar event lama
  /// tidak perlu dimigrasi; hanya nama tampilannya yang menjadi "Lainnya".
  static const other = 'organisasi';
}
