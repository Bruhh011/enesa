// ignore_for_file: avoid_relative_lib_imports
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/core/utils/app_exception.dart';
import '../lib/data/models/submission_draft.dart';
import '../lib/data/repositories/submission_repository.dart';
import '../lib/data/services/cloudinary_service.dart';
import '../lib/data/services/firestore_service.dart';

class MockFirestoreService extends Mock implements FirestoreService {}

class MockCloudinaryService extends Mock implements CloudinaryService {}

SubmissionDraft _draft(String role) {
  final d = DateTime(2030, 1, 10);
  return SubmissionDraft(
    userId: 'u1',
    userRole: role,
    title: 'Seminar',
    description: 'Deskripsi lengkap acara',
    categoryId: 'seminar',
    organizer: 'BEM',
    eventDate: d,
    startTime: '09:00',
    endTime: '12:00',
    location: 'Aula',
    quota: 50,
    registrationDeadline: d,
    registrationUrl: 'https://example.com',
    posterBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]),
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
        firestoreService: fs, cloudinaryService: cloudinary);
    when(() => cloudinary.uploadImage(any())).thenAnswer((_) async =>
        const CloudinaryUploadResult(
            url: 'https://res.cloudinary.com/x/image/upload/a.jpg',
            publicId: 'a'));
    when(() => fs.newEventId()).thenReturn('e1');
    when(() => fs.createEvent(any(), any())).thenAnswer((_) async {});
  });

  test('mahasiswa dengan 2 pengajuan pending ditolak sebelum upload', () async {
    when(() => fs.countPendingSubmissions('u1')).thenAnswer((_) async => 2);

    await expectLater(
        repo.submitEvent(_draft('user')), throwsA(isA<AppException>()));
    verifyNever(() => cloudinary.uploadImage(any()));
    verifyNever(() => fs.createEvent(any(), any()));
  });

  test('mahasiswa dengan 1 pengajuan pending masih boleh mengajukan', () async {
    when(() => fs.countPendingSubmissions('u1')).thenAnswer((_) async => 1);

    final event = await repo.submitEvent(_draft('user'));

    expect(event.status, 'pending');
    verify(() => fs.createEvent('e1', any())).called(1);
  });

  test('penyelenggara tidak dibatasi (jumlah tidak diperiksa)', () async {
    final event = await repo.submitEvent(_draft('organizer'));

    expect(event.status, 'pending');
    verifyNever(() => fs.countPendingSubmissions(any()));
  });

  test('admin tidak dibatasi', () async {
    await repo.submitEvent(_draft('admin'));
    verifyNever(() => fs.countPendingSubmissions(any()));
  });
}
