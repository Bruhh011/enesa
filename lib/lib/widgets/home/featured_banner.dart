import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../common/poster_image.dart';
import '../../data/models/event_model.dart';
import '../../router/app_routes.dart';

/// Banner highlight: event mendatang terdekat dengan pendaftaran terbuka.
class FeaturedBanner extends StatelessWidget {
  const FeaturedBanner({
    super.key,
    required this.event,
    required this.categoryName,
  });

  final EventModel event;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: () => context.push(Routes.eventDetailPath(event.eventId)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 214,
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: 0.4,
                child: PosterImage(url: event.posterUrl, requestWidth: 900),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.primary.withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const _Pill(
                            label: 'UNGGULAN KAMPUS',
                            background: AppColors.accent,
                            foreground: Colors.black87),
                        const SizedBox(width: 8),
                        Flexible(
                          child: _Pill(
                            label: categoryName,
                            background: Colors.white24,
                            foreground: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.2),
                        ),
                        const SizedBox(height: 6),
                        DefaultTextStyle(
                          style: t.bodySmall!.copyWith(color: Colors.white70),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined,
                                  size: 13, color: Colors.white70),
                              const SizedBox(width: 6),
                              Text(AppDateFormat.date(event.eventDate)),
                              const SizedBox(width: 14),
                              const Icon(Icons.people_alt_outlined,
                                  size: 14, color: Colors.white70),
                              const SizedBox(width: 6),
                              Text('Kuota ${event.quota} Peserta'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Batas Pendaftaran',
                                      style: t.labelSmall
                                          ?.copyWith(color: Colors.white60)),
                                  Text(
                                    AppDateFormat.date(
                                        event.registrationDeadline),
                                    style: t.titleSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () => context.push(
                                  Routes.eventDetailPath(event.eventId)),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Lihat Acara'),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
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

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: foreground, fontWeight: FontWeight.w800, fontSize: 10),
      ),
    );
  }
}
