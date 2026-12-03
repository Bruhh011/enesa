import '../../data/models/event_model.dart';

/// Validasi kelengkapan data event sebelum dipublikasikan (approve).
class EventValidator {
  EventValidator._();

  static List<String> problems(EventModel e) {
    final p = <String>[];
    if (e.title.trim().isEmpty) p.add('judul kosong');
    if (e.description.trim().isEmpty) p.add('deskripsi kosong');
    if (e.categoryId.isEmpty) p.add('kategori belum dipilih');
    if (e.organizer.trim().isEmpty) p.add('penyelenggara kosong');
    if (e.location.trim().isEmpty) p.add('lokasi kosong');
    if (e.posterUrl.isEmpty) p.add('poster belum ada');
    if (e.quota < 1) p.add('kuota tidak valid');

    final uri = Uri.tryParse(e.registrationUrl.trim());
    final urlOk = uri != null &&
        uri.host.isNotEmpty &&
        (uri.scheme == 'http' || uri.scheme == 'https');
    if (!urlOk) p.add('link pendaftaran tidak valid');

    final d = e.eventDate;
    if (e.registrationDeadline.isAfter(DateTime(d.year, d.month, d.day, 23, 59))) {
      p.add('batas pendaftaran setelah tanggal acara');
    }
    if (e.hasEnded) p.add('tanggal acara sudah lewat');
    return p;
  }

  /// Pesan error bila tidak layak publish, null bila valid.
  static String? validateForPublish(EventModel e) {
    final p = problems(e);
    return p.isEmpty ? null : 'Data event belum lengkap: ${p.join(', ')}.';
  }
}
