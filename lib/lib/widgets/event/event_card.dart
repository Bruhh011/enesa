import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/date_formatter.dart';
import '../common/category_tag.dart';
import '../common/poster_image.dart';
import '../../data/models/event_model.dart';
import '../wishlist/wishlist_heart_button.dart';

/// Kartu event (poster, kategori, judul, penyelenggara, tanggal, lokasi).
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.categoryName,
    required this.onTap,
  });

  final EventModel event;
  final String categoryName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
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
                height: 116,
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
                        CategoryTag(
                          label: categoryName,
                          color: CategoryStyle.color(event.categoryId),
                        ),
                        const Spacer(),
                        WishlistHeartButton(eventId: event.eventId, event: event),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800, height: 1.25),
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                        icon: Icons.apartment_rounded, text: event.organizer),
                    _InfoRow(
                        icon: Icons.calendar_today_outlined,
                        text: AppDateFormat.date(event.eventDate)),
                    _InfoRow(
                        icon: Icons.location_on_outlined,
                        text: event.location),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text.isEmpty ? '-' : text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textSecondary, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}
