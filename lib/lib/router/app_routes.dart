class Routes {
  Routes._();
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';

  // Mahasiswa (bottom navigation)
  static const home = '/';
  static const explore = '/explore';
  static const organizers = '/organizers';
  static const wishlist = '/wishlist';
  static const profile = '/profile';

  static const organizerProfile = '/organizer/:id';
  static String organizerProfilePath(String id) => '/organizer/$id';
  static const eventDetail = '/event/:id';
  static String eventDetailPath(String id) => '/event/$id';
  static const submissionNew = '/submission/new';
  static const submissionStatus = '/submission/status';
  static const submissionEdit = '/submission/:id/edit';
  static String submissionEditPath(String id) => '/submission/$id/edit';
  static const notifications = '/notifications';

  // Admin
  static const adminDashboard = '/admin';
  static const adminApproval = '/admin/approval';
  static const adminEvents = '/admin/events';
  static const adminUsers = '/admin/users';
  static const adminProfile = '/admin/profile';
  static const adminEventNew = '/admin/events/new';
  static const adminEventEdit = '/admin/events/:id/edit';
  static String adminEventEditPath(String id) => '/admin/events/$id/edit';
}
