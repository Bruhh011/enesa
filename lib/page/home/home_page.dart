import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common/state_widgets.dart';
import '../../router/app_routes.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_event.dart';
import '../../bloc/event/event_state.dart';
import '../../widgets/event/event_card.dart';
import '../../widgets/event/latest_event_card.dart';
import '../../widgets/home/category_chips.dart';
import '../../widgets/home/featured_banner.dart';
import '../../widgets/home/home_header.dart';
import '../../widgets/home/home_search_bar.dart';
import '../../widgets/home/home_skeleton.dart';
import '../../widgets/home/section_header.dart';
import '../../widgets/common/adaptive_layout.dart';

/// Beranda mahasiswa. Hanya menampilkan event berstatus approved
/// (dijamin query Firestore + Security Rules).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<EventBloc, EventState>(
          builder: (context, state) {
            if (state is EventLoaded) return _HomeContent(state: state);
            if (state is EventError) {
              return ErrorState(
                message: state.message,
                onRetry: () =>
                    context.read<EventBloc>().add(const EventFetchRequested()),
              );
            }
            return const HomeSkeleton();
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});
  final EventLoaded state;

  @override
  Widget build(BuildContext context) {
    final upcoming = state.upcomingEvents;
    final latest = state.latestEvents;
    final featured = state.featuredEvent;

    void openDetail(String id) => context.push(Routes.eventDetailPath(id));
    void openExplore() => context.go(Routes.explore);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        HomeHeader(upcomingCount: upcoming.length),
        const SizedBox(height: 16),
        const HomeSearchBar(),
        const SizedBox(height: 20),

        if (state.events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: EmptyState(
              title: 'Belum Ada Event',
              message:
                  'Event yang disetujui admin akan muncul di sini. Coba ajukan event pertama kamu!',
            ),
          )
        else ...[
          if (featured != null) ...[
            FeaturedBanner(
              event: featured,
              categoryName: state.categoryName(featured.categoryId),
            ),
            const SizedBox(height: 24),
          ],

          // Kategori
          SectionHeader(
            title: 'Kategori Kegiatan',
            actionLabel: '${state.categories.length} Kategori',
            onAction: openExplore,
          ),
          const SizedBox(height: 12),
          CategoryChips(categories: state.categories),
          const SizedBox(height: 24),

          // Event Terbaru
          SectionHeader(
            title: 'Event Terbaru',
            subtitle: 'Baru saja dipublikasikan',
            actionLabel: 'Semua',
            onAction: openExplore,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 232,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: latest.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => LatestEventCard(
                event: latest[i],
                categoryName: state.categoryName(latest[i].categoryId),
                onTap: () => openDetail(latest[i].eventId),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Acara Mendatang
          SectionHeader(
            title: 'Acara Mendatang',
            subtitle: 'Kegiatan kampus yang akan segera berlangsung',
            actionLabel: 'Semua',
            onAction: openExplore,
          ),
          const SizedBox(height: 12),
          if (upcoming.isEmpty)
            const EmptyState(
              title: 'Tidak Ada Acara Mendatang',
              message: 'Belum ada kegiatan yang dijadwalkan.',
            )
          else
            AdaptiveWrap(
              children: [
                for (final e in upcoming.take(6))
                  EventCard(
                    event: e,
                    categoryName: state.categoryName(e.categoryId),
                    onTap: () => openDetail(e.eventId),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
