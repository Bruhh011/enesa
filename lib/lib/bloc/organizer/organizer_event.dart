import 'package:equatable/equatable.dart';

import '../../data/models/user_model.dart';

abstract class OrganizerEvent extends Equatable {
  const OrganizerEvent();
  @override
  List<Object?> get props => [];
}

class OrganizersFetchRequested extends OrganizerEvent {
  const OrganizersFetchRequested();
}

class OrganizersSearchChanged extends OrganizerEvent {
  const OrganizersSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// Event internal dari stream Firestore.
class OrganizersStreamUpdated extends OrganizerEvent {
  const OrganizersStreamUpdated(this.organizers);
  final List<UserModel> organizers;
  @override
  List<Object?> get props => [organizers];
}

class OrganizersStreamFailed extends OrganizerEvent {
  const OrganizersStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
