import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exception.dart';
import '../../core/utils/event_validator.dart';
import '../models/event_form_data.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

/// Operasi khusus admin: statistik, approval, dan CRUD event.
/// Hak akses sebenarnya ditegakkan oleh Firestore Security Rules.
class AdminRepository {
  AdminRepository({
    required FirestoreService firestoreService,
    required CloudinaryService cloudinaryService,
    required FirebaseAuthService authService,
  })  : _fs = firestoreService,
        _cloudinary = cloudinaryService,
        _auth = authService;

  final FirestoreService _fs;
  final CloudinaryService _cloudinary;
  final FirebaseAuthService _auth;

  Stream<List<EventModel>> watchAllEvents() => _fs
      .watchAllEvents()
      .map((snap) => snap.docs.map(EventModel.fromDoc).toList());

  Future<EventModel?> getEvent(String eventId) async {
    final doc = await _fs.getEvent(eventId);
    return doc.exists ? EventModel.fromDoc(doc) : null;
  }

  // ---------------- approval ----------------
  Future<void> approve({
    required EventModel event,
    required String adminUid,
  }) async {
    final problem = EventValidator.validateForPublish(event);
    if (problem != null) throw AppException(problem);
    await _fs.updateEvent(event.eventId, {
      'status': EventStatus.approved,
      'reviewedBy': adminUid,
      'reviewedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'rejectionReason': FieldValue.delete(),
    });
  }

  Future<void> reject({
    required String eventId,
    required String adminUid,
    required String reason,
  }) async {
    if (reason.trim().length < 5) {
      throw const AppException('Alasan penolakan minimal 5 karakter.');
    }
    await _fs.updateEvent(eventId, {
      'status': EventStatus.rejected,
      'reviewedBy': adminUid,
      'reviewedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'rejectionReason': reason.trim(),
    });
  }

  // ---------------- CRUD ----------------
  /// [publish] true -> langsung approved; false -> disimpan sebagai pending.
  Future<void> createEvent({
    required EventFormData data,
    required bool publish,
    required String adminUid,
  }) async {
    final bytes = data.posterBytes;
    if (bytes == null) throw const AppException('Poster event wajib diunggah.');
    final upload = await _cloudinary.uploadImage(bytes);
    final id = _fs.newEventId();

    final event = EventModel(
      eventId: id,
      title: data.title.trim(),
      description: data.description.trim(),
      categoryId: data.categoryId,
      organizer: data.organizer.trim(),
      eventDate: data.eventDate,
      startTime: data.startTime,
      endTime: data.endTime,
      location: data.location.trim(),
      posterUrl: upload.url,
      posterPublicId: upload.publicId,
      quota: data.quota,
      registrationDeadline: data.registrationDeadline,
      registrationUrl: data.registrationUrl.trim(),
      status: publish ? EventStatus.approved : EventStatus.pending,
      submittedBy: adminUid,
      createdAt: DateTime.now(),
    );
    final map = event.toCreateMap();
    if (publish) {
      map['reviewedBy'] = adminUid;
      map['reviewedAt'] = FieldValue.serverTimestamp();
    }
    await _fs.createEvent(id, map);
  }

  /// Status, pengaju, dan waktu pembuatan tidak diubah di sini.
  /// Poster lama tidak dihapus dari Cloudinary (butuh secret; lakukan lewat
  /// dashboard/lingkungan tepercaya).
  Future<void> updateEvent({
    required EventModel original,
    required EventFormData data,
  }) async {
    var url = original.posterUrl;
    var publicId = original.posterPublicId;
    final bytes = data.posterBytes;
    if (bytes != null) {
      final upload = await _cloudinary.uploadImage(bytes);
      url = upload.url;
      publicId = upload.publicId;
    }
    if (url.isEmpty) throw const AppException('Poster event wajib ada.');

    await _fs.updateEvent(original.eventId, {
      'title': data.title.trim(),
      'description': data.description.trim(),
      'categoryId': data.categoryId,
      'organizer': data.organizer.trim(),
      'eventDate': Timestamp.fromDate(data.eventDate),
      'startTime': data.startTime,
      'endTime': data.endTime,
      'location': data.location.trim(),
      'posterUrl': url,
      'posterPublicId': publicId,
      'quota': data.quota,
      'registrationDeadline': Timestamp.fromDate(data.registrationDeadline),
      'registrationUrl': data.registrationUrl.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteEvent(String eventId) => _fs.deleteEvent(eventId);

  // ---------------- pengguna ----------------
  static const _validRoles = [UserRole.user, UserRole.organizer, UserRole.admin];

  Stream<List<UserModel>> watchUsers() => _fs
      .watchUsers()
      .map((snap) => snap.docs.map(UserModel.fromDoc).toList());

  /// Membuat akun Auth + profil Firestore. Sesi admin tidak berubah.
  Future<void> createUser({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!_validRoles.contains(role)) {
      throw const AppException('Peran tidak valid.');
    }
    if (fullName.trim().isEmpty) {
      throw const AppException('Nama wajib diisi.');
    }
    if (password.length < 8) {
      throw const AppException('Password minimal 8 karakter.');
    }
    final uid = await _auth.createAccountSecondary(
      email: email,
      password: password,
      displayName: fullName.trim(),
    );
    try {
      await _fs.setUser(uid, {
        'uid': uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      throw const AppException(
          'Akun dibuat, tetapi profilnya gagal disimpan. Saat pertama kali '
          'login, akun ini akan mendapat profil mahasiswa.');
    }
  }

  Future<void> setUserRole(String uid, String role) async {
    if (!_validRoles.contains(role)) {
      throw const AppException('Peran tidak valid.');
    }
    await _fs.updateUser(uid, {
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// "Hapus" pengguna = nonaktifkan (tidak bisa login). Akun Firebase
  /// Authentication tidak bisa dihapus dari aplikasi tanpa backend/Admin SDK.
  Future<void> setUserDisabled(String uid, bool disabled) {
    return _fs.updateUser(uid, {
      'disabled': disabled,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
