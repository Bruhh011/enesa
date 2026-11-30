import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Data form pengajuan event (sebelum diunggah / disimpan).
class SubmissionDraft extends Equatable {
  const SubmissionDraft({
    required this.userId,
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
    required this.posterBytes,
  });

  final String userId;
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
  final Uint8List posterBytes;

  @override
  List<Object?> get props => [
        userId,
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
