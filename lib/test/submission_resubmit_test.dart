// ignore_for_file: avoid_relative_lib_imports
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/core/constants/app_constants.dart';
import '../lib/core/utils/app_exception.dart';
import '../lib/data/models/event_model.dart';
import '../lib/data/models/submission_draft.dart';
import '../lib/data/repositories/submission_repository.dart';
import '../lib/data/services/cloudinary_service.dart';
import '../lib/data/services/firestore_service.dart';

class MockFirestoreService extends Mock implements FirestoreService {}

class MockCloudinaryService extends Mock implements CloudinaryService {}

EventModel _original({
  String status = EventStatus.rejected,
  String submittedBy = 'u1',
}) {
  final date = DateTime(2030, 1, 10);
  return EventModel(
    eventId: 'e1',
    title: 'Seminar Lama',
    description: 'Deskripsi lama',
    categoryId: 'seminar',
    organizer: 'BEM',
    eventDate: date,
    startTime: '09:00',
    endTime: '12:00',
    location: 'Aula',
    posterUrl: 'https://res.cloudinary.com/x/lama.jpg',
    posterPublicId: 'lama',
    quota: 50,
    registrationDeadline: date,
    registrationUrl: 'https://example.com',
    status: status,
    submittedBy: submittedBy,
    createdAt: DateTime(2026, 1, 1),
    reviewedBy: 'admin',
    rejectionReason: 'Poster buram',
    reviewedAt: DateTime(2026, 1, 2),
  );
}

SubmissionDraft _draft({String role = UserRole.user, Uint8List? posterBytes}) {
  final d = DateTime(2030, 2, 10);
  return SubmissionDraft(
    userId: 'u1',
    userRole: role,
    title: 'Seminar Baru',
    description: 'Deskripsi baru',
    categoryId: 'seminar',
    organizer: 'BEM',
    eventDate: d,
    startTime: '10:00',
    endTime: '13:00',
    location: 'Aula Baru',
    quota: 75,
    registrationDeadline: d,
    registrationUrl: 'https://example.com/baru',
    posterBytes: posterBytes,
  );
}

void main() {
  late MockFirestoreService fs;
  late MockCloudinaryService cloudinary;
  late SubmissionRepository repo;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    fs = MockFirestoreService();
    cloudinary = MockCloudinaryService();
    repo = SubmissionRepository(
      firestoreService: fs,
      cloudinaryService: cloudinary,
    );
    when(() => fs.updateEvent(any(), any())).thenAnswer((_) async {});
    when(() => cloudinary.uploadImage(any())).thenAnswer(
      (_) async => const CloudinaryUploadResult(
        url: 'https://res.cloudinary.com/x/baru.jpg',
        publicId: 'baru',
      ),
    );
  });

  test('pengguna lain tidak boleh mengajukan ulang', () async {
    await expectLater(
      repo.resubmitEvent(
        original: _original(submittedBy: 'u2'),
        draft: _draft(),
      ),
      throwsA(isA<AppException>()),
    );
    verifyNever(() => fs.updateEvent(any(), any()));
  });

  test('hanya pengajuan ditolak yang dapat diajukan ulang', () async {
    await expectLater(
      repo.resubmitEvent(
        original: _original(status: EventStatus.approved),
        draft: _draft(),
      ),
      throwsA(isA<AppException>()),
    );
    verifyNever(() => fs.updateEvent(any(), any()));
  });

  test('batas pending mahasiswa tetap berlaku saat mengajukan ulang', () async {
    when(() => fs.countPendingSubmissions('u1')).thenAnswer((_) async => 2);

    await expectLater(
      repo.resubmitEvent(original: _original(), draft: _draft()),
      throwsA(isA<AppException>()),
    );
    verifyNever(() => cloudinary.uploadImage(any()));
    verifyNever(() => fs.updateEvent(any(), any()));
  });

  test('tanpa poster baru memakai poster lama dan kembali pending', () async {
    when(() => fs.countPendingSubmissions('u1')).thenAnswer((_) async => 0);

    final map = <String, dynamic>{};
    when(() => fs.updateEvent(any(), any())).thenAnswer((invocation) async {
      map.addAll(invocation.positionalArguments[1] as Map<String, dynamic>);
    });

    final result = await repo.resubmitEvent(
      original: _original(),
      draft: _draft(),
    );

    verifyNever(() => cloudinary.uploadImage(any()));
    expect(map['status'], EventStatus.pending);
    expect(map['posterUrl'], 'https://res.cloudinary.com/x/lama.jpg');
    expect(map.containsKey('rejectionReason'), isTrue);
    expect(result.status, EventStatus.pending);
    expect(result.posterUrl, 'https://res.cloudinary.com/x/lama.jpg');
    expect(result.rejectionReason, isNull);
  });

  test('poster baru diunggah dan menggantikan poster lama', () async {
    when(() => fs.countPendingSubmissions('u1')).thenAnswer((_) async => 0);

    final result = await repo.resubmitEvent(
      original: _original(),
      draft: _draft(
        posterBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2]),
      ),
    );

    verify(() => cloudinary.uploadImage(any())).called(1);
    expect(result.posterUrl, 'https://res.cloudinary.com/x/baru.jpg');
    expect(result.posterPublicId, 'baru');
  });
}
