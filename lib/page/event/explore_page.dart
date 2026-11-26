import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/common/state_widgets.dart';
import '../../router/app_routes.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_event.dart';
import '../../bloc/event/event_state.dart';
import '../../widgets/event/event_card.dart';
import '../../widgets/event/event_list_skeleton.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../data/models/event_model.dart';

/// Tab Jelajahi: seluruh event approved + search, filter kategori, sorting.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final s = context.read<EventBloc>().state;
    _controller = TextEditingController(text: s is EventLoaded ? s.query : '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<EventBloc, EventState>(
          // Sinkronkan kolom search bila query diubah dari Beranda.
          listenWhen: (_, curr) =>
              curr is EventLoaded && curr.query != _controller.text,
          listener: (_, state) =>
              _controller.text = (state as EventLoaded).query,
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jelajahi Acara',
                          style: t.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      Text('Temukan kegiatan terbaru di lingkungan UNESA',
                          style: t.bodySmall
                              ?.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => context
                            .read<EventBloc>()
                            .add(EventSearchRequested(v)),
                        decoration: InputDecoration(
                          hintText: 'Cari nama acara atau penyelenggara',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _controller.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Hapus pencarian',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _controller.clear();
                                    context
                                        .read<EventBloc>()
                                        .add(const EventSearchRequested(''));
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state is EventLoaded) ...[
                  _CategoryFilter(state: state),
                  _ResultBar(state: state),
                  Expanded(child: _ResultList(state: state)),
                ] else if (state is EventError)
                  Expanded(
                    child: ErrorState(
                      message: state.message,
                      onRetry: () => context
                          .read<EventBloc>()
                          .add(const EventFetchRequested()),
                    ),
                  )
                else
                  const Expanded(child: EventListSkeleton()),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.state});
  final EventLoaded state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EventBloc>();
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _chip(context, 'Semua', state.selectedCategoryId == null,
              () => bloc.add(const EventCategoryFilterChanged(null))),
          for (final c in state.categories)
            _chip(
              context,
              c.name,
              state.selectedCategoryId == c.categoryId,
              () => bloc.add(EventCategoryFilterChanged(c.categoryId)),
            ),
        ],
      ),
    );
  }

  Widget _chip(
      BuildContext context, String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ResultBar extends StatelessWidget {
  const _ResultBar({required this.state});
  final EventLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Menampilkan ${state.filteredEvents.length} acara',
              style: t.bodySmall?.copyWith(
                  color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
          PopupMenuButton<EventSort>(
            tooltip: 'Urutkan',
            initialValue: state.sort,
            onSelected: (s) =>
                context.read<EventBloc>().add(EventSortChanged(s)),
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: EventSort.nearest, child: Text('Tanggal terdekat')),
              PopupMenuItem(
                  value: EventSort.newest, child: Text('Terbaru ditambahkan')),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort_rounded,
                      size: 18, color: AppColors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    state.sort == EventSort.nearest ? 'Terdekat' : 'Terbaru',
                    style: t.labelLarge?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({required this.state});
  final EventLoaded state;

  @override
  Widget build(BuildContext context) {
    final events = state.filteredEvents;

    if (events.isEmpty) {
      final filtering =
          state.query.isNotEmpty || state.selectedCategoryId != null;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(
            title: filtering ? 'Acara Tidak Ditemukan' : 'Belum Ada Event',
            message: filtering
                ? 'Coba kata kunci atau kategori lain.'
                : 'Event yang disetujui admin akan tampil di sini.',
            icon: Icons.search_off_rounded,
          ),
          if (filtering)
            TextButton(
              onPressed: () {
                final bloc = context.read<EventBloc>();
                bloc.add(const EventSearchRequested(''));
                bloc.add(const EventCategoryFilterChanged(null));
              },
              child: const Text('Reset Filter'),
            ),
        ],
      );
    }

    return AdaptiveCardList<EventModel>(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      items: events,
      spacing: 12,
      itemBuilder: (context, e) {
        return EventCard(
          event: e,
          categoryName: state.categoryName(e.categoryId),
          onTap: () => context.push(Routes.eventDetailPath(e.eventId)),
        );
      },
    );
  }
}
