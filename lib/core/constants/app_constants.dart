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
}

class UserRole {
  UserRole._();
  static const user = 'user';
  static const admin = 'admin';
}

class AppStrings {
  AppStrings._();
  static const appName = 'E-NESA';
  static const tagline = 'Discover Your Campus Activities';
}
