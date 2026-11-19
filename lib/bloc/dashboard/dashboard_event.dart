import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class DashboardDataRequested extends DashboardEvent {
  const DashboardDataRequested();
}

/// Event internal dari stream Firestore.
class DashboardStreamUpdated extends DashboardEvent {
  const DashboardStreamUpdated(this.events);
  final List<EventModel> events;
  @override
  List<Object?> get props => [events];
}

class DashboardStreamFailed extends DashboardEvent {
  const DashboardStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
