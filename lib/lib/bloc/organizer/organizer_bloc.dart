import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/organizer_repository.dart';
import 'organizer_event.dart';
import 'organizer_state.dart';

/// Direktori penyelenggara (tab "Penyelenggara"): daftar realtime + pencarian.
class OrganizerBloc extends Bloc<OrganizerEvent, OrganizerState> {
  OrganizerBloc({required OrganizerRepository organizerRepository})
      : _repo = organizerRepository,
        super(const OrganizerInitial()) {
    on<OrganizersFetchRequested>(_onFetch);
    on<OrganizersStreamUpdated>(_onUpdated);
    on<OrganizersStreamFailed>((e, emit) => emit(OrganizerError(e.message)));
    on<OrganizersSearchChanged>(_onSearch);
  }

  final OrganizerRepository _repo;
  StreamSubscription<List<UserModel>>? _subscription;

  Future<void> _onFetch(
      OrganizersFetchRequested e, Emitter<OrganizerState> emit) async {
    emit(const OrganizerLoading());
    await _subscription?.cancel();
    _subscription = _repo.watchOrganizers().listen(
          (list) => add(OrganizersStreamUpdated(list)),
          onError: (Object err) =>
              add(OrganizersStreamFailed(ErrorMapper.message(err))),
        );
  }

  void _onUpdated(OrganizersStreamUpdated e, Emitter<OrganizerState> emit) {
    final current = state;
    emit(current is OrganizerLoaded
        ? current.copyWith(organizers: e.organizers)
        : OrganizerLoaded(organizers: e.organizers));
  }

  void _onSearch(OrganizersSearchChanged e, Emitter<OrganizerState> emit) {
    final current = state;
    if (current is OrganizerLoaded) emit(current.copyWith(query: e.query));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
