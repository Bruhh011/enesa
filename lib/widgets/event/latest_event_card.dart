import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/date_formatter.dart';
import '../common/category_tag.dart';
import '../common/poster_image.dart';
import '../../data/models/event_model.dart';
import '../wishlist/wishlist_heart_button.dart';

/// Kartu horizontal untuk section "Event Terbaru".
class LatestEventCard extends StatelessWidget {
  const LatestEventCard({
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
    return SizedBox(
      width: 232,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    PosterImage(
                      url: event.posterUrl,
                      width: double.infinity,
                      height: 118,
                      requestWidth: 500,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: WishlistHeartButton(
                        eventId: event.eventId,
                        event: event,
                        size: 30,
                        onDarkBackground: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CategoryTag(
                  label: categoryName,
                  color: CategoryStyle.color(event.categoryId),
                ),
                const SizedBox(height: 6),
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800, height: 1.25),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      AppDateFormat.date(event.eventDate),
                      style: t.bodySmall?.copyWith(
                          color: AppColors.textSecondary, fontSize: 11.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
