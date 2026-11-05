import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/event_model.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/wishlist/wishlist_bloc.dart';
import '../../bloc/wishlist/wishlist_event.dart';
import '../../bloc/wishlist/wishlist_state.dart';

/// Tombol hati: menambah/menghapus event dari wishlist lewat WishlistBloc.
/// Perubahan tampil seketika (optimistik); jika server menolak, dikembalikan.
class WishlistHeartButton extends StatelessWidget {
  const WishlistHeartButton({
    super.key,
    required this.eventId,
    this.event,
    this.size = 32,
    this.onDarkBackground = false,
  });

  final String eventId;

  /// Opsional; mempercepat tampil di tab Wishlist (tanpa fetch ulang).
  final EventModel? event;
  final double size;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final isSaved = context.select<WishlistBloc, bool>((bloc) {
      final s = bloc.state;
      return s is WishlistLoaded && s.contains(eventId);
    });

    return Semantics(
      button: true,
      label: isSaved ? 'Hapus dari wishlist' : 'Simpan ke wishlist',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final auth = context.read<AuthBloc>().state;
          if (auth is! AuthAuthenticated) return;
          final uid = auth.user.uid;
          context.read<WishlistBloc>().add(isSaved
              ? WishlistRemoveRequested(userId: uid, eventId: eventId)
              : WishlistAddRequested(
                  userId: uid, eventId: eventId, event: event));
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: onDarkBackground ? Colors.white : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(isSaved),
              size: size * 0.6,
              color: isSaved ? AppColors.error : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
