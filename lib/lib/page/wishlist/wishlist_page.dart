import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/common/state_widgets.dart';
import '../../data/models/event_model.dart';
import '../../router/app_routes.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_state.dart';
import '../../widgets/event/event_list_skeleton.dart';
import '../../bloc/wishlist/wishlist_bloc.dart';
import '../../bloc/wishlist/wishlist_event.dart';
import '../../bloc/wishlist/wishlist_state.dart';
import '../../widgets/wishlist/wishlist_event_card.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../widgets/common/app_dialog.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<WishlistBloc, WishlistState>(
          // Kegagalan aksi (add/remove) cukup lewat snackbar di UserShell;
          // jangan ganti daftar yang sudah tampil dengan layar error.
          buildWhen: (prev, curr) =>
              !(prev is WishlistLoaded && curr is WishlistError),
          builder: (context, state) {
            if (state is WishlistLoaded) return _WishlistContent(state: state);
            if (state is WishlistError) {
              return ErrorState(
                message: state.message,
                onRetry: () {
                  final auth = context.read<AuthBloc>().state;
                  if (auth is AuthAuthenticated) {
                    context
                        .read<WishlistBloc>()
                        .add(WishlistFetchRequested(auth.user.uid));
                  }
                },
              );
            }
            return const EventListSkeleton();
          },
        ),
      ),
    );
  }
}

class _WishlistContent extends StatelessWidget {
  const _WishlistContent({required this.state});
  final WishlistLoaded state;

  Future<void> _remove(BuildContext context, EventModel event) async {
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus dari wishlist?',
      message: '"${event.title}" akan dihapus dari wishlist Anda.',
      confirmLabel: 'Ya, Hapus',
      destructive: true,
    );
    if (ok != true || !context.mounted) return;
    context.read<WishlistBloc>().add(
        WishlistRemoveRequested(userId: auth.user.uid, eventId: event.eventId));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final eventState = context.watch<EventBloc>().state;
    String categoryName(String id) =>
        eventState is EventLoaded ? eventState.categoryName(id) : 'Umum';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text('Wishlist Saya',
            style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        Text('Daftar kegiatan kampus yang ingin kamu ikuti atau pantau',
            style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        if (state.events.isEmpty && state.resolving)
          const SizedBox(height: 320, child: EventListSkeleton())
        else if (state.events.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const EmptyState(
                  title: 'Wishlist Masih Kosong',
                  message:
                      'Ketuk ikon hati pada acara yang menarik untuk menyimpannya di sini.',
                  icon: Icons.favorite_border_rounded,
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => context.go(Routes.explore),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Jelajahi Acara'),
                  ),
                ),
              ],
            ),
          )
        else ...[
          AdaptiveWrap(
            children: [
              for (final e in state.events)
                WishlistEventCard(
                  event: e,
                  categoryName: categoryName(e.categoryId),
                  onTap: () => context.push(Routes.eventDetailPath(e.eventId)),
                  onRemove: () => _remove(context, e),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite_border_rounded,
                        color: AppColors.secondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Ingin simpan acara lain?',
                          style: t.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Ketuk ikon hati pada kartu acara di Beranda atau Jelajahi untuk menyimpan kegiatan yang ingin kamu ikuti nanti.',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.go(Routes.explore),
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: const Text('Cari Acara Menarik Lainnya'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
