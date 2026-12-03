import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';

abstract class ApprovalEvent extends Equatable {
  const ApprovalEvent();
  @override
  List<Object?> get props => [];
}

class ApprovalFetchRequested extends ApprovalEvent {
  const ApprovalFetchRequested();
}

class ApprovalApproveRequested extends ApprovalEvent {
  const ApprovalApproveRequested({required this.event, required this.adminUid});
  final EventModel event;
  final String adminUid;
  @override
  List<Object?> get props => [event, adminUid];
}

class ApprovalRejectRequested extends ApprovalEvent {
  const ApprovalRejectRequested({
    required this.event,
    required this.adminUid,
    required this.reason,
  });
  final EventModel event;
  final String adminUid;
  final String reason;
  @override
  List<Object?> get props => [event, adminUid, reason];
}

class ApprovalSearchChanged extends ApprovalEvent {
  const ApprovalSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// `status == null` berarti semua status.
class ApprovalFilterChanged extends ApprovalEvent {
  const ApprovalFilterChanged(this.status);
  final String? status;
  @override
  List<Object?> get props => [status];
}

/// Event internal dari stream Firestore.
class ApprovalStreamUpdated extends ApprovalEvent {
  const ApprovalStreamUpdated(this.events);
  final List<EventModel> events;
  @override
  List<Object?> get props => [events];
}

class ApprovalStreamFailed extends ApprovalEvent {
  const ApprovalStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
