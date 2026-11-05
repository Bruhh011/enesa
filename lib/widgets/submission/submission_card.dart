import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/event_model.dart';
import '../common/poster_image.dart';
import 'status_badge.dart';

/// Kartu pengajuan: poster, nama, tanggal pengajuan, status, alasan penolakan.
class SubmissionCard extends StatelessWidget {
  const SubmissionCard({super.key, required this.event, this.onTap});
  final EventModel event;

  /// Hanya aktif untuk event approved (sudah publik).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final rejected = event.status == EventStatus.rejected;
    final hint = switch (event.status) {
      EventStatus.approved => 'Telah disetujui dan dipublikasikan.',
      EventStatus.rejected => null,
      _ => 'Sedang menunggu pemeriksaan admin.',
    };

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PosterImage(
                    url: event.posterUrl,
                    width: 72,
                    height: 72,
                    requestWidth: 200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge(status: event.status),
                        const SizedBox(height: 6),
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800, height: 1.25),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Diajukan ${AppDateFormat.date(event.createdAt)}',
                          style: t.bodySmall?.copyWith(
                              color: AppColors.textSecondary, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hint != null) ...[
                const SizedBox(height: 10),
                Text(hint,
                    style: t.bodySmall
                        ?.copyWith(color: AppColors.textSecondary)),
              ],
              if (rejected) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Alasan penolakan',
                          style: t.labelSmall?.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        (event.rejectionReason?.trim().isNotEmpty ?? false)
                            ? event.rejectionReason!
                            : 'Tidak ada alasan yang dicantumkan.',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
