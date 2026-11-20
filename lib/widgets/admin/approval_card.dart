import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/event_model.dart';
import '../common/category_tag.dart';
import '../common/poster_image.dart';
import '../submission/status_badge.dart';

/// Kartu pengajuan untuk admin: info ringkas + tombol Tolak / Setujui.
class ApprovalCard extends StatelessWidget {
  const ApprovalCard({
    super.key,
    required this.event,
    required this.categoryName,
    required this.processing,
    required this.onTap,
    required this.onApprove,
    required this.onReject,
  });

  final EventModel event;
  final String categoryName;
  final bool processing;
  final VoidCallback onTap;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final canApprove = event.status != EventStatus.approved;
    final canReject = event.status != EventStatus.rejected;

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
                    width: 78,
                    height: 96,
                    requestWidth: 250,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CategoryTag(
                              label: categoryName,
                              color: CategoryStyle.color(event.categoryId),
                            ),
                            const Spacer(),
                            StatusBadge(status: event.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800, height: 1.25),
                        ),
                        const SizedBox(height: 4),
                        Text(event.organizer,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySmall?.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w700)),
                        Text(
                          'Acara ${AppDateFormat.date(event.eventDate)}',
                          style: t.bodySmall?.copyWith(
                              color: AppColors.textSecondary, fontSize: 11.5),
                        ),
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
              const SizedBox(height: 10),
              if (processing)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(minHeight: 3),
                )
              else
                Row(
                  children: [
                    if (canReject)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onReject,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: Text(event.status == EventStatus.approved
                              ? 'Tarik / Tolak'
                              : 'Tolak'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            minimumSize: const Size(0, 40),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    if (canReject && canApprove) const SizedBox(width: 10),
                    if (canApprove)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onApprove,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Setujui'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
