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
    final upload = await _cloudinary.uploadImage(draft.posterBytes);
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

  Stream<List<EventModel>> watchMySubmissions(String userId) {
    return _fs
        .watchSubmissionsBy(userId)
        .map((snap) => snap.docs.map(EventModel.fromDoc).toList());
  }
}
