import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/url_opener.dart';
import '../../data/models/event_model.dart';
import '../common/poster_image.dart';
import '../event/event_info_tile.dart';
import '../submission/status_badge.dart';
import '../common/app_dialog.dart';

enum ReviewAction { approve, reject }

/// Panel "Peninjauan Pengajuan" (versi mobile: bottom sheet).
/// Mengembalikan aksi yang dipilih admin; eksekusi dilakukan pemanggil.
Future<ReviewAction?> showReviewSheet(
  BuildContext context, {
  required EventModel event,
  required String categoryName,
}) {
  return showModalBottomSheet<ReviewAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => ReviewSheet(event: event, categoryName: categoryName),
  );
}

class ReviewSheet extends StatelessWidget {
  const ReviewSheet({
    super.key,
    required this.event,
    required this.categoryName,
  });
  final EventModel event;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final canApprove = event.status != EventStatus.approved;
    final canReject = event.status != EventStatus.rejected;

    return FractionallySizedBox(
      heightFactor: 0.94,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Peninjauan Pengajuan',
                      style: t.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.apartment_rounded,
                          color: AppColors.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(event.organizer,
                                style: t.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            Text(
                                'Diajukan ${AppDateFormat.date(event.createdAt)}',
                                style: t.bodySmall?.copyWith(
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      StatusBadge(status: event.status),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child:
                        PosterImage(url: event.posterUrl, requestWidth: 900),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Nama Acara Diajukan',
                    style: t.labelSmall
                        ?.copyWith(color: AppColors.textSecondary)),
                Text(event.title,
                    style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, height: 1.25)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: EventInfoTile(
                          icon: Icons.category_outlined,
                          label: 'Kategori',
                          value: categoryName),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: EventInfoTile(
                          icon: Icons.people_alt_outlined,
                          label: 'Kuota Peserta',
                          value: '${event.quota} Peserta'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: EventInfoTile(
                          icon: Icons.event_available_outlined,
                          label: 'Batas Registrasi',
                          value: AppDateFormat.date(event.registrationDeadline)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: EventInfoTile(
                          icon: Icons.calendar_today_outlined,
                          label: 'Tanggal Pelaksanaan',
                          value: AppDateFormat.date(event.eventDate)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                EventInfoTile(
                    icon: Icons.schedule_rounded,
                    label: 'Waktu',
                    value:
                        AppDateFormat.timeRange(event.startTime, event.endTime)),
                const SizedBox(height: 10),
                EventInfoTile(
                    icon: Icons.location_on_outlined,
                    label: 'Tempat Pelaksanaan',
                    value: event.location),
                const SizedBox(height: 16),
                Text('Deskripsi Lengkap Acara',
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(event.description,
                      style: t.bodyMedium?.copyWith(height: 1.5)),
                ),
                const SizedBox(height: 16),
                Text('Tautan Pendaftaran Eksternal',
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      final ok = await UrlOpener.open(event.registrationUrl);
                      if (!ok && context.mounted) {
                        showErrorDialog(
                          context,
                          title: 'Tautan Tidak Dapat Dibuka',
                          message: 'Tautan pendaftaran tidak dapat dibuka.',
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.link_rounded,
                              color: AppColors.secondary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(event.registrationUrl,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodyMedium?.copyWith(
                                    color: AppColors.secondary)),
                          ),
                          const Icon(Icons.open_in_new_rounded,
                              size: 18, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                ),
                if (event.status == EventStatus.rejected) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Alasan penolakan: ${(event.rejectionReason?.trim().isNotEmpty ?? false) ? event.rejectionReason! : '-'}',
                      style: t.bodySmall,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (canReject)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(context).pop(ReviewAction.reject),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(canApprove
                            ? 'Tolak Pengajuan'
                            : 'Tarik / Tolak'),
                      ),
                    ),
                  if (canReject && canApprove) const SizedBox(width: 10),
                  if (canApprove)
                    Expanded(
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.of(context).pop(ReviewAction.approve),
                        child: const Text('Setujui Acara'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
