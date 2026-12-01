import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';
import '../../data/models/user_model.dart';

abstract class OrganizerProfileState extends Equatable {
  const OrganizerProfileState();
  @override
  List<Object?> get props => [];
}

class OrganizerProfileInitial extends OrganizerProfileState {
  const OrganizerProfileInitial();
}

class OrganizerProfileLoading extends OrganizerProfileState {
  const OrganizerProfileLoading();
}

class OrganizerProfileLoaded extends OrganizerProfileState {
  const OrganizerProfileLoaded({required this.organizer, required this.events});

  final UserModel organizer;

  /// Event approved milik penyelenggara (urut tanggal naik).
  final List<EventModel> events;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  List<EventModel> get upcoming =>
      events.where((e) => !e.eventDate.isBefore(_today)).toList();

  List<EventModel> get past => events
      .where((e) => e.eventDate.isBefore(_today))
      .toList()
    ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

  @override
  List<Object?> get props => [organizer, events];
}

class OrganizerProfileError extends OrganizerProfileState {
  const OrganizerProfileError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
