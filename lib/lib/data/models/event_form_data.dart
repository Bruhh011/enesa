import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Hasil isian form event (dipakai form pengajuan mahasiswa & form admin).
class EventFormData extends Equatable {
  const EventFormData({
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

  /// null pada mode edit bila poster tidak diganti.
  final Uint8List? posterBytes;

  @override
  List<Object?> get props => [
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
