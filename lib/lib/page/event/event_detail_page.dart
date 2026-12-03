import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/category_style.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/url_opener.dart';
import '../../widgets/common/category_tag.dart';
import '../../widgets/common/poster_image.dart';
import '../../widgets/common/skeleton_box.dart';
import '../../widgets/common/state_widgets.dart';
import '../../data/models/event_model.dart';
import '../../router/app_routes.dart';
import '../../widgets/wishlist/wishlist_heart_button.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_event.dart';
import '../../bloc/event/event_state.dart';
import '../../widgets/event/event_info_tile.dart';
import '../../widgets/common/app_dialog.dart';

/// Detail event. Dibungkus `BlocProvider<EventBloc>` khusus halaman ini
/// (lihat router).
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Acara'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: BlocBuilder<EventBloc, EventState>(
              builder: (context, state) => WishlistHeartButton(
                eventId: eventId,
                event: state is EventDetailLoaded ? state.event : null,
                size: 38,
                onDarkBackground: true,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<EventBloc, EventState>(
        builder: (context, state) {
          if (state is EventDetailLoaded) {
            return _DetailBody(
                event: state.event, categoryName: state.categoryName);
          }
          if (state is EventError) {
            return ErrorState(
              message: state.message,
              onRetry: () => context
                  .read<EventBloc>()
                  .add(EventDetailRequested(eventId)),
            );
          }
          return const _DetailSkeleton();
        },
      ),
      bottomNavigationBar: BlocBuilder<EventBloc, EventState>(
        builder: (context, state) {
          if (state is! EventDetailLoaded) return const SizedBox.shrink();
          return _RegisterBar(event: state.event);
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.event, required this.categoryName});
  final EventModel event;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final open = event.canRegister;
    final ended = event.hasEnded;

    final poster = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PosterImage(
                url: event.posterUrl, requestWidth: 900, fit: BoxFit.cover),
            Positioned(
              left: 12,
              top: 12,
              child: CategoryTag(
                label: categoryName,
                color: CategoryStyle.color(event.categoryId),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: _StatusBadge(open: open, ended: ended),
            ),
          ],
        ),
      ),
    );

    final info = <Widget>[
      Text(event.title,
          style: t.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800, height: 1.25)),
      const SizedBox(height: 8),
      Row(
        children: [
          const Icon(Icons.apartment_rounded,
              size: 16, color: AppColors.secondary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(event.organizer,
                style: t.bodyMedium?.copyWith(
                    color: AppColors.secondary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: EventInfoTile(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal Pelaksanaan',
              value: AppDateFormat.date(event.eventDate),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: EventInfoTile(
              icon: Icons.schedule_rounded,
              label: 'Waktu',
              value: AppDateFormat.timeRange(event.startTime, event.endTime),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      EventInfoTile(
        icon: Icons.location_on_outlined,
        label: 'Lokasi',
        value: event.location,
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: EventInfoTile(
              icon: Icons.people_alt_outlined,
              label: 'Kuota Peserta',
              value: '${event.quota} Peserta',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: EventInfoTile(
              icon: Icons.event_available_outlined,
              label: 'Batas Pendaftaran',
              value: AppDateFormat.date(event.registrationDeadline),
              highlight: open,
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text('Deskripsi',
          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          event.description.isEmpty
              ? 'Belum ada deskripsi untuk acara ini.'
              : event.description,
          style: t.bodyMedium?.copyWith(height: 1.55),
        ),
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      // Layar lebar / landscape: poster di kiri, informasi di kanan.
      if (constraints.maxWidth >= 840) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      flex: 5, child: SingleChildScrollView(child: poster)),
                  const SizedBox(width: 24),
                  Expanded(flex: 6, child: ListView(children: info)),
                ],
              ),
            ),
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [poster, const SizedBox(height: 16), ...info],
      );
    });
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.open, required this.ended});
  final bool open;
  final bool ended;

  @override
  Widget build(BuildContext context) {
    final color = ended
        ? AppColors.textSecondary
        : (open ? AppColors.success : AppColors.error);
    final label = ended
        ? 'Acara Berakhir'
        : (open ? 'Pendaftaran Dibuka' : 'Pendaftaran Ditutup');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class _RegisterBar extends StatelessWidget {
  const _RegisterBar({required this.event});
  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final canRegister =
        event.canRegister && event.registrationUrl.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canRegister
                    ? () async {
                        final ok = await UrlOpener.open(event.registrationUrl);
                        if (!ok && context.mounted) {
                          showErrorDialog(
                            context,
                            title: 'Tautan Tidak Dapat Dibuka',
                            message:
                                'Tautan pendaftaran tidak dapat dibuka. Coba lagi nanti atau hubungi penyelenggara.',
                          );
                        }
                      }
                    : null,
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text(event.hasEnded
                    ? 'Acara Berakhir'
                    : (event.isRegistrationOpen
                        ? 'Daftar Sekarang'
                        : 'Pendaftaran Ditutup')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: const [
        SkeletonBox(height: 240, radius: 20),
        SizedBox(height: 16),
        SkeletonBox(height: 24),
        SizedBox(height: 8),
        SkeletonBox(width: 180, height: 16),
        SizedBox(height: 16),
        Row(children: [
          Expanded(child: SkeletonBox(height: 62, radius: 16)),
          SizedBox(width: 10),
          Expanded(child: SkeletonBox(height: 62, radius: 16)),
        ]),
        SizedBox(height: 10),
        SkeletonBox(height: 62, radius: 16),
        SizedBox(height: 20),
        SkeletonBox(height: 140, radius: 16),
      ],
    );
  }
}
