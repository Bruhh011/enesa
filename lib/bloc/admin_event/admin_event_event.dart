import 'package:equatable/equatable.dart';

import '../../data/models/event_form_data.dart';
import '../../data/models/event_model.dart';

abstract class AdminEventEvent extends Equatable {
  const AdminEventEvent();
  @override
  List<Object?> get props => [];
}

/// Instance daftar: berlangganan seluruh event.
class AdminEventFetchRequested extends AdminEventEvent {
  const AdminEventFetchRequested();
}

class AdminEventSearchChanged extends AdminEventEvent {
  const AdminEventSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// `status == null` berarti semua status.
class AdminEventStatusFilterChanged extends AdminEventEvent {
  const AdminEventStatusFilterChanged(this.status);
  final String? status;
  @override
  List<Object?> get props => [status];
}

/// Instance form: memuat kategori (+ event bila mode edit).
class AdminEventFormRequested extends AdminEventEvent {
  const AdminEventFormRequested({this.eventId});
  final String? eventId;
  @override
  List<Object?> get props => [eventId];
}

class AdminEventCreateRequested extends AdminEventEvent {
  const AdminEventCreateRequested({
    required this.data,
    required this.publish,
    required this.adminUid,
  });
  final EventFormData data;
  final bool publish;
  final String adminUid;
  @override
  List<Object?> get props => [data, publish, adminUid];
}

class AdminEventUpdateRequested extends AdminEventEvent {
  const AdminEventUpdateRequested({required this.original, required this.data});
  final EventModel original;
  final EventFormData data;
  @override
  List<Object?> get props => [original, data];
}

class AdminEventDeleteRequested extends AdminEventEvent {
  const AdminEventDeleteRequested(this.event);
  final EventModel event;
  @override
  List<Object?> get props => [event];
}

/// Event internal dari stream Firestore.
class AdminEventsStreamUpdated extends AdminEventEvent {
  const AdminEventsStreamUpdated(this.events);
  final List<EventModel> events;
  @override
  List<Object?> get props => [events];
}

class AdminEventsStreamFailed extends AdminEventEvent {
  const AdminEventsStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
