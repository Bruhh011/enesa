import '../models/event_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

/// Data publik penyelenggara: direktori, profil, dan event miliknya.
class OrganizerRepository {
  OrganizerRepository(this._fs);
  final FirestoreService _fs;

  /// Penyelenggara aktif, urut nama.
  Stream<List<UserModel>> watchOrganizers() {
    return _fs.watchOrganizers().map((snap) {
      final list =
          snap.docs.map(UserModel.fromDoc).where((u) => !u.disabled).toList();
      list.sort((a, b) =>
          a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
      return list;
    });
  }

  /// null bila tidak ada, bukan penyelenggara, atau dinonaktifkan.
  Future<UserModel?> getOrganizer(String uid) async {
    final doc = await _fs.getUser(uid);
    if (!doc.exists) return null;
    final user = UserModel.fromDoc(doc);
    return (user.isOrganizer && !user.disabled) ? user : null;
  }

  /// Event approved milik penyelenggara, urut tanggal acara (terdekat dulu).
  Stream<List<EventModel>> watchApprovedEventsBy(String uid) {
    return _fs.watchApprovedEventsBy(uid).map((snap) {
      final list = snap.docs.map(EventModel.fromDoc).toList();
      list.sort((a, b) => a.eventDate.compareTo(b.eventDate));
      return list;
    });
  }
}
