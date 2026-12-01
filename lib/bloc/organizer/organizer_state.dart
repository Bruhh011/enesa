import 'package:equatable/equatable.dart';

import '../../data/models/user_model.dart';

abstract class OrganizerState extends Equatable {
  const OrganizerState();
  @override
  List<Object?> get props => [];
}

class OrganizerInitial extends OrganizerState {
  const OrganizerInitial();
}

class OrganizerLoading extends OrganizerState {
  const OrganizerLoading();
}

class OrganizerLoaded extends OrganizerState {
  const OrganizerLoaded({required this.organizers, this.query = ''});

  final List<UserModel> organizers;
  final String query;

  List<UserModel> get filtered {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return organizers;
    return organizers.where((u) => u.fullName.toLowerCase().contains(q)).toList();
  }

  OrganizerLoaded copyWith({List<UserModel>? organizers, String? query}) =>
      OrganizerLoaded(
        organizers: organizers ?? this.organizers,
        query: query ?? this.query,
      );

  @override
  List<Object?> get props => [organizers, query];
}

class OrganizerError extends OrganizerState {
  const OrganizerError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
