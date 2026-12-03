import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/firestore_parsers.dart';

class EventModel extends Equatable {
  const EventModel({
    required this.eventId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.organizer,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.posterUrl,
    this.posterPublicId = '',
    required this.quota,
    required this.registrationDeadline,
    required this.registrationUrl,
    required this.status,
    required this.submittedBy,
    required this.createdAt,
    this.updatedAt,
    this.reviewedBy,
    this.rejectionReason,
    this.reviewedAt,
  });

  final String eventId;
  final String title;
  final String description;
  final String categoryId;
  final String organizer;
  final DateTime eventDate;
  final String startTime;
  final String endTime;
  final String location;
  final String posterUrl;
  final String posterPublicId;
  final int quota;
  final DateTime registrationDeadline;
  final String registrationUrl;
  final String status;
  final String submittedBy;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? reviewedBy;
  final String? rejectionReason;
  final DateTime? reviewedAt;

  bool get isApproved => status == EventStatus.approved;
  bool get isRegistrationOpen => DateTime.now().isBefore(registrationDeadline);

  /// Waktu selesai acara. Bila `endTime` tidak valid, dianggap berakhir pada
  /// akhir hari pelaksanaan (23:59).
  DateTime get eventEndDateTime {
    final parts = endTime.split(':');
    final hour = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final minute = parts.length == 2 ? int.tryParse(parts[1]) : null;
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return DateTime(eventDate.year, eventDate.month, eventDate.day, 23, 59);
    }
    return DateTime(
        eventDate.year, eventDate.month, eventDate.day, hour, minute);
  }

  bool hasEndedAt(DateTime now) => !now.isBefore(eventEndDateTime);

  /// Event dianggap lewat masa setelah jam selesai pada tanggal acara.
  bool get hasEnded => hasEndedAt(DateTime.now());

  /// Approved tetapi sudah lewat masa -> ditampilkan sebagai "Berakhir".
  bool get isEnded => isApproved && hasEnded;

  /// Status efektif untuk tampilan. Nilai [EventStatus.ended] tidak disimpan.
  String get effectiveStatus => isEnded ? EventStatus.ended : status;

  /// Boleh mendaftar bila sudah disetujui, belum berakhir, dan masih terbuka.
  bool get canRegister => isApproved && !hasEnded && isRegistrationOpen;

  factory EventModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final eventDate = parseTimestamp(d['eventDate']) ?? DateTime.now();
    return EventModel(
      eventId: doc.id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      categoryId: d['categoryId'] as String? ?? '',
      organizer: d['organizer'] as String? ?? '',
      eventDate: eventDate,
      startTime: d['startTime'] as String? ?? '',
      endTime: d['endTime'] as String? ?? '',
      location: d['location'] as String? ?? '',
      posterUrl: d['posterUrl'] as String? ?? '',
      posterPublicId: d['posterPublicId'] as String? ?? '',
      quota: (d['quota'] as num?)?.toInt() ?? 0,
      registrationDeadline:
          parseTimestamp(d['registrationDeadline']) ?? eventDate,
      registrationUrl: d['registrationUrl'] as String? ?? '',
      status: d['status'] as String? ?? EventStatus.pending,
      submittedBy: d['submittedBy'] as String? ?? '',
      createdAt: parseTimestamp(d['createdAt']) ?? eventDate,
      updatedAt: parseTimestamp(d['updatedAt']),
      reviewedBy: d['reviewedBy'] as String?,
      rejectionReason: d['rejectionReason'] as String?,
      reviewedAt: parseTimestamp(d['reviewedAt']),
    );
  }

  /// Dipakai saat membuat dokumen baru (pengajuan / admin create).
  Map<String, dynamic> toCreateMap() => {
        'eventId': eventId,
        'title': title,
        'description': description,
        'categoryId': categoryId,
        'organizer': organizer,
        'eventDate': Timestamp.fromDate(eventDate),
        'startTime': startTime,
        'endTime': endTime,
        'location': location,
        'posterUrl': posterUrl,
        'posterPublicId': posterPublicId,
        'quota': quota,
        'registrationDeadline': Timestamp.fromDate(registrationDeadline),
        'registrationUrl': registrationUrl,
        'status': status,
        'submittedBy': submittedBy,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  @override
  List<Object?> get props => [
        eventId,
        title,
        description,
        categoryId,
        organizer,
        eventDate,
        startTime,
        endTime,
        location,
        posterUrl,
        posterPublicId,
        quota,
        registrationDeadline,
        registrationUrl,
        status,
        submittedBy,
        createdAt,
        updatedAt,
        reviewedBy,
        rejectionReason,
        reviewedAt,
      ];
}
