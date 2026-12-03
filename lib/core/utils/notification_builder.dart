import '../../data/models/app_notification.dart';
import '../../data/models/event_model.dart';
import '../constants/app_constants.dart';

/// Membangun notifikasi in-app dari daftar pengajuan milik pengguna.
class NotificationBuilder {
  NotificationBuilder._();

  static List<AppNotification> fromSubmissions(
    List<EventModel> events, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final items = <AppNotification>[];

    for (final e in events) {
      final reviewedAt = e.reviewedAt ?? e.updatedAt ?? e.createdAt;
      switch (e.status) {
        case EventStatus.rejected:
          final reason = e.rejectionReason?.trim() ?? '';
          items.add(
            AppNotification(
              id: '${e.eventId}-rejected',
              type: AppNotificationType.rejected,
              title: 'Pengajuan Ditolak',
              message: reason.isEmpty
                  ? '"${e.title}" ditolak oleh admin.'
                  : '"${e.title}" ditolak: $reason',
              timestamp: reviewedAt,
              eventId: e.eventId,
            ),
          );
          break;
        case EventStatus.approved:
          items.add(
            AppNotification(
              id: '${e.eventId}-approved',
              type: AppNotificationType.approved,
              title: 'Pengajuan Disetujui',
              message: '"${e.title}" telah disetujui dan dipublikasikan.',
              timestamp: reviewedAt,
              eventId: e.eventId,
            ),
          );
          if (e.hasEndedAt(reference)) {
            items.add(
              AppNotification(
                id: '${e.eventId}-ended',
                type: AppNotificationType.ended,
                title: 'Acara Telah Berakhir',
                message:
                    '"${e.title}" telah selesai dan ditarik dari daftar publik.',
                timestamp: e.eventEndDateTime,
                eventId: e.eventId,
              ),
            );
          }
          break;
        case EventStatus.pending:
          items.add(
            AppNotification(
              id: '${e.eventId}-pending',
              type: AppNotificationType.pending,
              title: 'Menunggu Pemeriksaan',
              message: '"${e.title}" sedang ditinjau oleh admin.',
              timestamp: e.createdAt,
              eventId: e.eventId,
            ),
          );
          break;
        default:
          break;
      }
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }
}
