import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/url_opener.dart';
import '../common/category_tag.dart';
import '../common/poster_image.dart';
import '../../data/models/event_model.dart';

/// Kartu wishlist: status pendaftaran, info singkat, hapus, detail & daftar.
class WishlistEventCard extends StatelessWidget {
  const WishlistEventCard({
    super.key,
    required this.event,
    required this.categoryName,
    required this.onTap,
    required this.onRemove,
  });

  final EventModel event;
  final String categoryName;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  ({String label, Color color}) get _status {
    final left = event.registrationDeadline.difference(DateTime.now());
    if (left.isNegative) {
      return (label: 'Pendaftaran Ditutup', color: AppColors.error);
    }
    if (left.inDays < 3) {
      return (label: 'Segera Ditutup', color: const Color(0xFFD97706));
    }
    return (label: 'Pendaftaran Buka', color: AppColors.success);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final status = _status;
    final canRegister =
        event.isRegistrationOpen && event.registrationUrl.trim().isNotEmpty;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterImage(
                url: event.posterUrl,
                width: 92,
                height: 132,
                requestWidth: 300,
                borderRadius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            status.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelSmall?.copyWith(
                                color: status.color,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onRemove,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.delete_outline_rounded,
                                size: 20, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    CategoryTag(
                      label: categoryName,
                      color: CategoryStyle.color(event.categoryId),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800, height: 1.25),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppDateFormat.date(event.eventDate)} • ${event.organizer}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(
                          color: AppColors.textSecondary, fontSize: 11.5),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: onTap,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Detail Acara',
                              style: TextStyle(fontSize: 12)),
                        ),
                        if (canRegister) ...[
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final ok =
                                  await UrlOpener.open(event.registrationUrl);
                              if (!ok) {
                                messenger
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(const SnackBar(
                                    content: Text(
                                        'Tautan pendaftaran tidak dapat dibuka.'),
                                    backgroundColor: AppColors.error,
                                  ));
                              }
                            },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Daftar',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
