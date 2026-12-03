import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exception.dart';
import '../models/event_model.dart';
import '../models/submission_draft.dart';
import '../services/cloudinary_service.dart';
import '../services/firestore_service.dart';

class SubmissionRepository {
  SubmissionRepository({
    required FirestoreService firestoreService,
    required CloudinaryService cloudinaryService,
  })  : _fs = firestoreService,
        _cloudinary = cloudinaryService;

  final FirestoreService _fs;
  final CloudinaryService _cloudinary;

  /// 1) upload poster ke Cloudinary, 2) simpan event ke Firestore.
  /// Status SELALU 'pending' di sini; Security Rules menegakkannya di server.
  Future<EventModel> submitEvent(SubmissionDraft draft) async {
    // Mahasiswa umum dibatasi jumlah pengajuan pending sekaligus.
    // Pengajuan yang sudah disetujui/ditolak tidak dihitung.
    if (draft.userRole == UserRole.user) {
      final pending = await _fs.countPendingSubmissions(draft.userId);
      if (pending >= AppLimits.maxPendingForStudent) {
        throw AppException(
          'Anda sudah memiliki $pending pengajuan yang menunggu pemeriksaan '
          '(maksimal ${AppLimits.maxPendingForStudent}). Tunggu hingga admin '
          'memprosesnya sebelum mengajukan lagi.',
        );
      }
    }
    final bytes = draft.posterBytes;
    if (bytes == null) {
      throw const AppException('Poster event wajib diunggah.');
    }
    final upload = await _cloudinary.uploadImage(bytes);
    final id = _fs.newEventId();

    final event = EventModel(
      eventId: id,
      title: draft.title.trim(),
      description: draft.description.trim(),
      categoryId: draft.categoryId,
      organizer: draft.organizer.trim(),
      eventDate: draft.eventDate,
      startTime: draft.startTime,
      endTime: draft.endTime,
      location: draft.location.trim(),
      posterUrl: upload.url,
      posterPublicId: upload.publicId,
      quota: draft.quota,
      registrationDeadline: draft.registrationDeadline,
      registrationUrl: draft.registrationUrl.trim(),
      status: EventStatus.pending,
      submittedBy: draft.userId,
      createdAt: DateTime.now(),
    );
    await _fs.createEvent(id, event.toCreateMap());
    return event;
  }

  /// null bila tidak ada atau bukan milik [userId].
  Future<EventModel?> getOwnSubmission({
    required String eventId,
    required String userId,
  }) async {
    final doc = await _fs.getEvent(eventId);
    if (!doc.exists) return null;
    final event = EventModel.fromDoc(doc);
    return event.submittedBy == userId ? event : null;
  }

  /// Ajukan ulang pengajuan yang ditolak. Status kembali ke pending dan
  /// metadata penolakan dibersihkan. Poster lama dipakai bila tidak diganti.
  Future<EventModel> resubmitEvent({
    required EventModel original,
    required SubmissionDraft draft,
  }) async {
    if (original.submittedBy != draft.userId) {
      throw const AppException(
          'Anda hanya dapat mengubah pengajuan milik sendiri.');
    }
    if (original.status != EventStatus.rejected) {
      throw const AppException(
          'Hanya pengajuan yang ditolak yang dapat diajukan ulang.');
    }
    if (draft.userRole == UserRole.user) {
      final pending = await _fs.countPendingSubmissions(draft.userId);
      if (pending >= AppLimits.maxPendingForStudent) {
        throw AppException(
          'Anda sudah memiliki $pending pengajuan yang menunggu pemeriksaan '
          '(maksimal ${AppLimits.maxPendingForStudent}). Tunggu hingga admin '
          'memprosesnya sebelum mengajukan ulang.',
        );
      }
    }

    var posterUrl = original.posterUrl;
    var posterPublicId = original.posterPublicId;
    final bytes = draft.posterBytes;
    if (bytes != null) {
      final upload = await _cloudinary.uploadImage(bytes);
      posterUrl = upload.url;
      posterPublicId = upload.publicId;
    }
    if (posterUrl.isEmpty) {
      throw const AppException('Poster event wajib ada.');
    }

    await _fs.updateEvent(original.eventId, {
      'title': draft.title.trim(),
      'description': draft.description.trim(),
      'categoryId': draft.categoryId,
      'organizer': draft.organizer.trim(),
      'eventDate': Timestamp.fromDate(draft.eventDate),
      'startTime': draft.startTime,
      'endTime': draft.endTime,
      'location': draft.location.trim(),
      'posterUrl': posterUrl,
      'posterPublicId': posterPublicId,
      'quota': draft.quota,
      'registrationDeadline': Timestamp.fromDate(draft.registrationDeadline),
      'registrationUrl': draft.registrationUrl.trim(),
      'status': EventStatus.pending,
      'updatedAt': FieldValue.serverTimestamp(),
      'rejectionReason': FieldValue.delete(),
      'reviewedBy': FieldValue.delete(),
      'reviewedAt': FieldValue.delete(),
    });

    return EventModel(
      eventId: original.eventId,
      title: draft.title.trim(),
      description: draft.description.trim(),
      categoryId: draft.categoryId,
      organizer: draft.organizer.trim(),
      eventDate: draft.eventDate,
      startTime: draft.startTime,
      endTime: draft.endTime,
      location: draft.location.trim(),
      posterUrl: posterUrl,
      posterPublicId: posterPublicId,
      quota: draft.quota,
      registrationDeadline: draft.registrationDeadline,
      registrationUrl: draft.registrationUrl.trim(),
      status: EventStatus.pending,
      submittedBy: original.submittedBy,
      createdAt: original.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Stream<List<EventModel>> watchMySubmissions(String userId) {
    return _fs
        .watchSubmissionsBy(userId)
        .map((snap) => snap.docs.map(EventModel.fromDoc).toList());
  }
}
