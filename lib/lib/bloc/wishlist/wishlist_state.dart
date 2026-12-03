import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';
import '../../data/models/wishlist_model.dart';

abstract class WishlistState extends Equatable {
  const WishlistState();
  @override
  List<Object?> get props => [];
}

class WishlistInitial extends WishlistState {
  const WishlistInitial();
}

class WishlistLoading extends WishlistState {
  const WishlistLoading();
}

class WishlistLoaded extends WishlistState {
  const WishlistLoaded({
    required this.items,
    required this.events,
    this.resolving = false,
  });

  /// Dokumen wishlist (urut terbaru).
  final List<WishlistModel> items;

  /// Detail event yang masih tersedia (approved) untuk item wishlist.
  final List<EventModel> events;

  /// true selama detail event untuk item wishlist masih diambil.
  final bool resolving;

  bool contains(String eventId) => items.any((i) => i.eventId == eventId);

  @override
  List<Object?> get props => [items, events, resolving];
}

class WishlistError extends WishlistState {
  const WishlistError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
