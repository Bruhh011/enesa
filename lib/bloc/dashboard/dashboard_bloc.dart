import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/error_mapper.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/admin_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

/// Statistik dihitung dari data Firestore aktual (stream realtime,
/// maksimal 300 event terbaru).
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required AdminRepository adminRepository})
      : _repo = adminRepository,
        super(const DashboardInitial()) {
    on<DashboardDataRequested>(_onRequested);
    on<DashboardStreamUpdated>(_onUpdated);
    on<DashboardStreamFailed>((e, emit) => emit(DashboardError(e.message)));
  }

  final AdminRepository _repo;
  StreamSubscription<List<EventModel>>? _subscription;

  Future<void> _onRequested(
      DashboardDataRequested e, Emitter<DashboardState> emit) async {
    emit(const DashboardLoading());
    await _subscription?.cancel();
    _subscription = _repo.watchAllEvents().listen(
          (events) => add(DashboardStreamUpdated(events)),
          onError: (Object err) =>
              add(DashboardStreamFailed(ErrorMapper.message(err))),
        );
  }

  void _onUpdated(DashboardStreamUpdated e, Emitter<DashboardState> emit) {
    final events = e.events; // terbaru dulu
    int count(String s) => events.where((x) => x.status == s).length;
    emit(DashboardLoaded(
      total: events.length,
      pending: count(EventStatus.pending),
      approved: count(EventStatus.approved),
      rejected: count(EventStatus.rejected),
      recentPending: events
          .where((x) => x.status == EventStatus.pending)
          .take(3)
          .toList(),
      latestEvents: events.take(5).toList(),
    ));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
