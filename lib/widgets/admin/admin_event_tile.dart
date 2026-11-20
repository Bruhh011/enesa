import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/event_model.dart';
import '../common/poster_image.dart';
import '../submission/status_badge.dart';

/// Baris ringkas event untuk dashboard & Kelola Acara.
class AdminEventTile extends StatelessWidget {
  const AdminEventTile({
    super.key,
    required this.event,
    required this.onTap,
    this.trailing,
  });

  final EventModel event;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              PosterImage(
                url: event.posterUrl,
                width: 60,
                height: 60,
                requestWidth: 200,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800, height: 1.25),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${event.organizer} • ${AppDateFormat.shortDate(event.eventDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(
                          color: AppColors.textSecondary, fontSize: 11.5),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge(status: event.status),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
