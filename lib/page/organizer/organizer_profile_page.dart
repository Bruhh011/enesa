import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_state.dart';
import '../../bloc/organizer_profile/organizer_profile_bloc.dart';
import '../../bloc/organizer_profile/organizer_profile_event.dart';
import '../../bloc/organizer_profile/organizer_profile_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cloudinary_url.dart';
import '../../router/app_routes.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_card.dart';
import '../../widgets/event/event_list_skeleton.dart';
import '../../widgets/home/section_header.dart';
import '../../data/models/event_model.dart';

/// Profil publik penyelenggara: identitas, ringkasan, dan acaranya.
/// Dibungkus `BlocProvider<OrganizerProfileBloc>` (lihat router).
class OrganizerProfilePage extends StatelessWidget {
  const OrganizerProfilePage({super.key, required this.organizerId});
  final String organizerId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Penyelenggara'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
      ),
      body: BlocBuilder<OrganizerProfileBloc, OrganizerProfileState>(
        builder: (context, state) {
          if (state is OrganizerProfileLoaded) return _Content(state: state);
          if (state is OrganizerProfileError) {
            return ErrorState(
              message: state.message,
              onRetry: () => context
                  .read<OrganizerProfileBloc>()
                  .add(OrganizerProfileRequested(organizerId)),
            );
          }
          return const EventListSkeleton();
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});
  final OrganizerProfileLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final o = state.organizer;
    final photo = o.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    final initial =
        o.fullName.isNotEmpty ? o.fullName.characters.first.toUpperCase() : '?';
    final eventState = context.watch<EventBloc>().state;
    String categoryName(String id) =>
        eventState is EventLoaded ? eventState.categoryName(id) : 'Umum';

    Widget card(EventModel event) => EventCard(
          event: event,
          categoryName: categoryName(event.categoryId),
          onTap: () => context.push(Routes.eventDetailPath(event.eventId)),
        );

    final upcoming = state.upcoming;
    final past = state.past;

    return MaxWidth(
      maxWidth: 960,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.accent.withValues(alpha: 0.25),
                    backgroundImage: hasPhoto
                        ? NetworkImage(CloudinaryUrl.avatar(photo, size: 256))
                        : null,
                    child: hasPhoto
                        ? null
                        : Text(initial,
                            style: t.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 14),
                Text(o.fullName,
                    textAlign: TextAlign.center,
                    style: t.titleLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Penyelenggara',
                      style: t.labelMedium?.copyWith(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _StatTile(
                      label: 'Acara Mendatang', value: upcoming.length)),
              const SizedBox(width: 12),
              Expanded(
                  child:
                      _StatTile(label: 'Total Acara', value: state.events.length)),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Acara Mendatang',
            subtitle: 'Kegiatan yang akan datang dari penyelenggara ini',
          ),
          const SizedBox(height: 12),
          if (upcoming.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text('Belum ada acara mendatang.',
                  textAlign: TextAlign.center,
                  style:
                      t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            )
          else
            AdaptiveWrap(children: [for (final e in upcoming) card(e)]),
          if (past.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionHeader(title: 'Acara Sebelumnya'),
            const SizedBox(height: 12),
            AdaptiveWrap(children: [for (final e in past.take(10)) card(e)]),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value',
              style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          Text(label,
              style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
