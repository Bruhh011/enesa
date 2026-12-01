import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/event_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/organizer_repository.dart';
import 'organizer_profile_event.dart';
import 'organizer_profile_state.dart';

/// Profil publik satu penyelenggara + event approved miliknya (realtime).
class OrganizerProfileBloc
    extends Bloc<OrganizerProfileEvent, OrganizerProfileState> {
  OrganizerProfileBloc({required OrganizerRepository organizerRepository})
      : _repo = organizerRepository,
        super(const OrganizerProfileInitial()) {
    on<OrganizerProfileRequested>(_onRequested);
    on<OrganizerEventsUpdated>(_onEvents);
    on<OrganizerEventsFailed>(
        (e, emit) => emit(OrganizerProfileError(e.message)));
  }

  final OrganizerRepository _repo;
  StreamSubscription<List<EventModel>>? _subscription;
  UserModel? _organizer;

  Future<void> _onRequested(OrganizerProfileRequested e,
      Emitter<OrganizerProfileState> emit) async {
    emit(const OrganizerProfileLoading());
    await _subscription?.cancel();
    try {
      final organizer = await _repo.getOrganizer(e.organizerId);
      if (organizer == null) {
        emit(const OrganizerProfileError(
            'Penyelenggara tidak ditemukan atau sudah tidak aktif.'));
        return;
      }
      _organizer = organizer;
      _subscription = _repo.watchApprovedEventsBy(organizer.uid).listen(
            (events) => add(OrganizerEventsUpdated(events)),
            onError: (Object err) =>
                add(OrganizerEventsFailed(ErrorMapper.message(err))),
          );
    } catch (err) {
      emit(OrganizerProfileError(ErrorMapper.message(err)));
    }
  }

  void _onEvents(
      OrganizerEventsUpdated e, Emitter<OrganizerProfileState> emit) {
    final organizer = _organizer;
    if (organizer == null) return;
    emit(OrganizerProfileLoaded(organizer: organizer, events: e.events));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
