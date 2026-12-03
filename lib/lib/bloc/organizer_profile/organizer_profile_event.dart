import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';

abstract class OrganizerProfileEvent extends Equatable {
  const OrganizerProfileEvent();
  @override
  List<Object?> get props => [];
}

class OrganizerProfileRequested extends OrganizerProfileEvent {
  const OrganizerProfileRequested(this.organizerId);
  final String organizerId;
  @override
  List<Object?> get props => [organizerId];
}

/// Event internal dari stream Firestore.
class OrganizerEventsUpdated extends OrganizerProfileEvent {
  const OrganizerEventsUpdated(this.events);
  final List<EventModel> events;
  @override
  List<Object?> get props => [events];
}

class OrganizerEventsFailed extends OrganizerProfileEvent {
  const OrganizerEventsFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
