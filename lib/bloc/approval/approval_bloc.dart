import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/category_repository.dart';
import 'approval_event.dart';
import 'approval_state.dart';

class ApprovalBloc extends Bloc<ApprovalEvent, ApprovalState> {
  ApprovalBloc({
    required AdminRepository adminRepository,
    required CategoryRepository categoryRepository,
  })  : _repo = adminRepository,
        _categoryRepo = categoryRepository,
        super(const ApprovalInitial()) {
    on<ApprovalFetchRequested>(_onFetch);
    on<ApprovalStreamUpdated>(_onUpdated);
    on<ApprovalStreamFailed>((e, emit) => emit(ApprovalError(e.message)));
    on<ApprovalSearchChanged>(_onSearch);
    on<ApprovalFilterChanged>(_onFilter);
    on<ApprovalApproveRequested>(_onApprove);
    on<ApprovalRejectRequested>(_onReject);
  }

  final AdminRepository _repo;
  final CategoryRepository _categoryRepo;
  StreamSubscription<List<EventModel>>? _subscription;
  List<CategoryModel> _categories = const [];

  Future<void> _onFetch(
      ApprovalFetchRequested e, Emitter<ApprovalState> emit) async {
    emit(const ApprovalLoading());
    await _subscription?.cancel();
    _categories = await _categoryRepo.getCategories();
    _subscription = _repo.watchAllEvents().listen(
          (events) => add(ApprovalStreamUpdated(events)),
          onError: (Object err) =>
              add(ApprovalStreamFailed(ErrorMapper.message(err))),
        );
  }

  void _onUpdated(ApprovalStreamUpdated e, Emitter<ApprovalState> emit) {
    final current = state;
    emit(current is ApprovalLoaded
        ? current.copyWith(events: e.events, categories: _categories)
        : ApprovalLoaded(events: e.events, categories: _categories));
  }

  void _onSearch(ApprovalSearchChanged e, Emitter<ApprovalState> emit) {
    final current = state;
    if (current is ApprovalLoaded) emit(current.copyWith(query: e.query));
  }

  void _onFilter(ApprovalFilterChanged e, Emitter<ApprovalState> emit) {
    final current = state;
    if (current is! ApprovalLoaded) return;
    emit(e.status == null
        ? current.copyWith(clearFilter: true)
        : current.copyWith(statusFilter: e.status));
  }

  Future<void> _onApprove(
      ApprovalApproveRequested e, Emitter<ApprovalState> emit) async {
    _setProcessing(e.event.eventId, true, emit);
    try {
      await _repo.approve(event: e.event, adminUid: e.adminUid);
      _setProcessing(e.event.eventId, false, emit);
      _notify(
          ApprovalSuccess('"${e.event.title}" disetujui dan dipublikasikan.'),
          emit);
    } catch (err) {
      _setProcessing(e.event.eventId, false, emit);
      _notify(ApprovalError(ErrorMapper.message(err)), emit);
    }
  }

  Future<void> _onReject(
      ApprovalRejectRequested e, Emitter<ApprovalState> emit) async {
    _setProcessing(e.event.eventId, true, emit);
    try {
      await _repo.reject(
          eventId: e.event.eventId, adminUid: e.adminUid, reason: e.reason);
      _setProcessing(e.event.eventId, false, emit);
      _notify(ApprovalSuccess('"${e.event.title}" ditolak.'), emit);
    } catch (err) {
      _setProcessing(e.event.eventId, false, emit);
      _notify(ApprovalError(ErrorMapper.message(err)), emit);
    }
  }

  void _setProcessing(String id, bool on, Emitter<ApprovalState> emit) {
    final s = state;
    if (s is! ApprovalLoaded) return;
    final set = {...s.processingIds};
    on ? set.add(id) : set.remove(id);
    emit(s.copyWith(processingIds: set));
  }

  /// Kirim notifikasi sekali pakai (Success/Error) lalu pulihkan daftar.
  void _notify(ApprovalState message, Emitter<ApprovalState> emit) {
    final loaded = state;
    emit(message);
    if (loaded is ApprovalLoaded) emit(loaded);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
