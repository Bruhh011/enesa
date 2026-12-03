import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Data form pengajuan event (sebelum diunggah / disimpan).
class SubmissionDraft extends Equatable {
  const SubmissionDraft({
    required this.userId,
    required this.userRole,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.organizer,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.quota,
    required this.registrationDeadline,
    required this.registrationUrl,
    this.posterBytes,
  });

  final String userId;

  /// Peran pengaju (user / organizer / admin) untuk menerapkan batas pengajuan.
  final String userRole;
  final String title;
  final String description;
  final String categoryId;
  final String organizer;
  final DateTime eventDate;
  final String startTime;
  final String endTime;
  final String location;
  final int quota;
  final DateTime registrationDeadline;
  final String registrationUrl;

  /// null pada mode edit bila poster lama tidak diganti.
  final Uint8List? posterBytes;

  @override
  List<Object?> get props => [
        userId,
        userRole,
        title,
        description,
        categoryId,
        organizer,
        eventDate,
        startTime,
        endTime,
        location,
        quota,
        registrationDeadline,
        registrationUrl,
        posterBytes,
      ];
}
