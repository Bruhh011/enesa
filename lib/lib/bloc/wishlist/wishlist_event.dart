import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';
import '../../data/models/wishlist_model.dart';

abstract class WishlistEvent extends Equatable {
  const WishlistEvent();
  @override
  List<Object?> get props => [];
}

class WishlistFetchRequested extends WishlistEvent {
  const WishlistFetchRequested(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

class WishlistAddRequested extends WishlistEvent {
  const WishlistAddRequested({
    required this.userId,
    required this.eventId,
    this.event,
  });
  final String userId;
  final String eventId;

  /// Opsional: bila diberikan, wishlist bisa langsung menampilkan event
  /// tanpa fetch ulang.
  final EventModel? event;
  @override
  List<Object?> get props => [userId, eventId, event];
}

class WishlistRemoveRequested extends WishlistEvent {
  const WishlistRemoveRequested({required this.userId, required this.eventId});
  final String userId;
  final String eventId;
  @override
  List<Object?> get props => [userId, eventId];
}

class WishlistReset extends WishlistEvent {
  const WishlistReset();
}

/// Event internal dari stream Firestore.
class WishlistStreamUpdated extends WishlistEvent {
  const WishlistStreamUpdated(this.items);
  final List<WishlistModel> items;
  @override
  List<Object?> get props => [items];
}

class WishlistStreamFailed extends WishlistEvent {
  const WishlistStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
