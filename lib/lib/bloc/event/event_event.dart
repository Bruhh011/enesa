import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';
import 'event_state.dart';

abstract class EventEvent extends Equatable {
  const EventEvent();
  @override
  List<Object?> get props => [];
}

class EventFetchRequested extends EventEvent {
  const EventFetchRequested();
}

class EventSearchRequested extends EventEvent {
  const EventSearchRequested(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// `categoryId == null` berarti "Semua kategori".
class EventCategoryFilterChanged extends EventEvent {
  const EventCategoryFilterChanged(this.categoryId);
  final String? categoryId;
  @override
  List<Object?> get props => [categoryId];
}

class EventSortChanged extends EventEvent {
  const EventSortChanged(this.sort);
  final EventSort sort;
  @override
  List<Object?> get props => [sort];
}

class EventDetailRequested extends EventEvent {
  const EventDetailRequested(this.eventId);
  final String eventId;
  @override
  List<Object?> get props => [eventId];
}

class EventReset extends EventEvent {
  const EventReset();
}

/// Event internal dari stream Firestore.
class EventsStreamUpdated extends EventEvent {
  const EventsStreamUpdated(this.events);
  final List<EventModel> events;
  @override
  List<Object?> get props => [events];
}

class EventsStreamFailed extends EventEvent {
  const EventsStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
