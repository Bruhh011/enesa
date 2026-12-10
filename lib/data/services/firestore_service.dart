import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';

typedef JsonMap = Map<String, dynamic>;

/// Lapisan tipis di atas Cloud Firestore SDK. Tidak ada query di widget UI.
class FirestoreService {
  FirestoreService(this._db);
  final FirebaseFirestore _db;

  CollectionReference<JsonMap> get _users =>
      _db.collection(FirestorePaths.users);
  CollectionReference<JsonMap> get _events =>
      _db.collection(FirestorePaths.events);
  CollectionReference<JsonMap> get _categories =>
      _db.collection(FirestorePaths.categories);
  CollectionReference<JsonMap> _wishlistItems(String uid) => _db
      .collection(FirestorePaths.wishlists)
      .doc(uid)
      .collection(FirestorePaths.wishlistItems);

  // ----- users -----
  Future<DocumentSnapshot<JsonMap>> getUser(String uid) =>
      _users.doc(uid).get();
  Future<void> setUser(String uid, JsonMap data) => _users.doc(uid).set(data);
  Future<void> updateUser(String uid, JsonMap data) =>
      _users.doc(uid).update(data);

  Future<void> addFcmToken(String uid, String token) => _users.doc(uid).update({
    'fcmTokens': FieldValue.arrayUnion([token]),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> removeFcmToken(String uid, String token) =>
      _users.doc(uid).update({
        'fcmTokens': FieldValue.arrayRemove([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Admin: seluruh pengguna, terbaru dulu.
  Stream<QuerySnapshot<JsonMap>> watchUsers({int limit = 300}) {
    return _users
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  // ----- events -----
  /// Hanya event approved yang belum lewat tanggal pelaksanaan.
  /// Butuh composite index: events (status ASC, eventDate ASC).
  Stream<QuerySnapshot<JsonMap>> watchApprovedEvents({int limit = 100}) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    return _events
        .where('status', isEqualTo: EventStatus.approved)
        .where(
          'eventDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday),
        )
        .orderBy('eventDate')
        .limit(limit)
        .snapshots();
  }

  String newEventId() => _events.doc().id;

  Future<void> createEvent(String eventId, JsonMap data) =>
      _events.doc(eventId).set(data);

  /// Pengajuan milik satu pengguna.
  /// Butuh composite index: events (submittedBy ASC, createdAt DESC).
  Stream<QuerySnapshot<JsonMap>> watchSubmissionsBy(String uid) {
    return _events
        .where('submittedBy', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Admin: seluruh event (semua status), terbaru dulu.
  /// Security Rules membatasi akses ini hanya untuk admin.
  Stream<QuerySnapshot<JsonMap>> watchAllEvents({int limit = 300}) {
    return _events
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  Future<void> updateEvent(String eventId, JsonMap data) =>
      _events.doc(eventId).update(data);

  Future<void> deleteEvent(String eventId) => _events.doc(eventId).delete();

  /// Daftar akun berperan penyelenggara (filter satu field: tanpa index).
  Stream<QuerySnapshot<JsonMap>> watchOrganizers() =>
      _users.where('role', isEqualTo: UserRole.organizer).snapshots();

  /// Event approved milik satu penyelenggara. Filter kesetaraan ganda:
  /// tidak butuh composite index (diurutkan di sisi klien).
  Stream<QuerySnapshot<JsonMap>> watchApprovedEventsBy(String uid) => _events
      .where('submittedBy', isEqualTo: uid)
      .where('status', isEqualTo: EventStatus.approved)
      .snapshots();

  /// Jumlah pengajuan pending milik satu pengguna (maks. 10 dibaca).
  /// Filter kesetaraan ganda: tidak butuh composite index.
  Future<int> countPendingSubmissions(String uid) async {
    final snap = await _events
        .where('submittedBy', isEqualTo: uid)
        .where('status', isEqualTo: EventStatus.pending)
        .limit(10)
        .get();
    return snap.size;
  }

  Future<DocumentSnapshot<JsonMap>> getEvent(String eventId) =>
      _events.doc(eventId).get();

  // ----- categories -----
  Future<QuerySnapshot<JsonMap>> getCategories() => _categories.get();

  // ----- wishlist -----
  Stream<QuerySnapshot<JsonMap>> watchWishlist(String uid) {
    return _wishlistItems(uid).orderBy('addedAt', descending: true).snapshots();
  }

  /// Document ID = eventId, sehingga event yang sama tidak mungkin tersimpan
  /// dua kali. `set` biasa (bukan transaksi) langsung tampil di cache lokal
  /// lewat latency compensation, jadi UI responsif.
  Future<void> addWishlistItem(String uid, String eventId) {
    return _wishlistItems(uid).doc(eventId).set({
      'eventId': eventId,
      'userId': uid,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeWishlistItem(String uid, String eventId) =>
      _wishlistItems(uid).doc(eventId).delete();
}
