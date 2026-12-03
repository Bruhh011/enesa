import 'package:equatable/equatable.dart';

enum AppNotificationType { pending, approved, rejected, ended }

/// Notifikasi in-app yang diturunkan dari siklus pengajuan event pengguna.
/// Tidak disimpan di Firestore; selalu mengikuti data event terbaru.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.eventId,
  });

  final String id;
  final AppNotificationType type;
  final String title;
  final String message;
  final DateTime timestamp;
  final String eventId;

  @override
  List<Object?> get props => [id, type, title, message, timestamp, eventId];
}
