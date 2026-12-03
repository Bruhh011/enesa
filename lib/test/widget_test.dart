// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../lib/core/constants/app_constants.dart';
import '../lib/core/utils/notification_builder.dart';
import '../lib/data/models/app_notification.dart';
import '../lib/data/models/event_model.dart';

EventModel _event({
  String id = 'e1',
  String status = EventStatus.approved,
  DateTime? eventDate,
  String endTime = '12:00',
  DateTime? registrationDeadline,
  DateTime? reviewedAt,
  String? rejectionReason,
}) {
  final date = eventDate ?? DateTime.now().add(const Duration(days: 1));
  return EventModel(
    eventId: id,
    title: 'Seminar Teknologi',
    description: 'Deskripsi',
    categoryId: 'seminar',
    organizer: 'BEM',
    eventDate: date,
    startTime: '09:00',
    endTime: endTime,
    location: 'Aula',
    posterUrl: 'https://example.com/poster.jpg',
    quota: 50,
    registrationDeadline:
        registrationDeadline ?? date.add(const Duration(days: 1)),
    registrationUrl: 'https://example.com',
    status: status,
    submittedBy: 'u1',
    createdAt: DateTime(2026, 1, 1),
    reviewedAt: reviewedAt,
    rejectionReason: rejectionReason,
  );
}

void main() {
  group('EventModel lifecycle', () {
    test('event yang jam selesainya sudah lewat dianggap berakhir', () {
      final event = _event(
        eventDate: DateTime.now().subtract(const Duration(days: 1)),
        endTime: '10:00',
      );

      expect(event.hasEnded, isTrue);
      expect(event.effectiveStatus, EventStatus.ended);
      expect(event.canRegister, isFalse);
    });

    test('event mendatang tetap approved dan bisa didaftar', () {
      final event = _event(
        eventDate: DateTime.now().add(const Duration(days: 2)),
        registrationDeadline: DateTime.now().add(const Duration(days: 1)),
      );

      expect(event.hasEnded, isFalse);
      expect(event.effectiveStatus, EventStatus.approved);
      expect(event.canRegister, isTrue);
    });

    test('endTime tidak valid dianggap berakhir akhir hari', () {
      final event = _event(
        eventDate: DateTime(2026, 5, 10),
        endTime: 'tidak-valid',
      );

      expect(event.eventEndDateTime, DateTime(2026, 5, 10, 23, 59));
    });
  });

  group('NotificationBuilder', () {
    final now = DateTime(2026, 5, 10, 12);

    test('menghasilkan notifikasi ditolak dengan alasan', () {
      final items = NotificationBuilder.fromSubmissions([
        _event(
          status: EventStatus.rejected,
          reviewedAt: now.subtract(const Duration(hours: 1)),
          rejectionReason: 'Poster kurang jelas',
        ),
      ], now: now);

      expect(items, hasLength(1));
      expect(items.single.type, AppNotificationType.rejected);
      expect(items.single.message, contains('Poster kurang jelas'));
    });

    test('event approved yang berakhir menambah notifikasi ended', () {
      final items = NotificationBuilder.fromSubmissions([
        _event(
          id: 'e2',
          eventDate: now.subtract(const Duration(days: 1)),
          reviewedAt: now.subtract(const Duration(days: 2)),
        ),
      ], now: now);

      expect(items.map((e) => e.type).toSet(), {
        AppNotificationType.approved,
        AppNotificationType.ended,
      });
    });

    test('daftar diurutkan dari yang terbaru', () {
      final items = NotificationBuilder.fromSubmissions([
        _event(id: 'pending', status: EventStatus.pending),
        _event(
          id: 'rejected',
          status: EventStatus.rejected,
          reviewedAt: now.subtract(const Duration(hours: 2)),
          rejectionReason: 'Lokasi tidak jelas',
        ),
      ], now: now);

      expect(items.first.timestamp.isAfter(items.last.timestamp), isTrue);
    });
  });
}
