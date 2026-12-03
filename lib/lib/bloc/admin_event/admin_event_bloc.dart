import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/category_repository.dart';
import 'admin_event_event.dart';
import 'admin_event_state.dart';

/// Dua peran instance: (1) daftar Kelola Acara (Fetch/Search/Filter/Delete),
/// (2) form tambah/edit (FormRequested/Create/Update).
class AdminEventBloc extends Bloc<AdminEventEvent, AdminEventState> {
  AdminEventBloc({
    required AdminRepository adminRepository,
    required CategoryRepository categoryRepository,
  })  : _repo = adminRepository,
        _categoryRepo = categoryRepository,
        super(const AdminEventInitial()) {
    on<AdminEventFetchRequested>(_onFetch);
    on<AdminEventsStreamUpdated>(_onUpdated);
    on<AdminEventsStreamFailed>((e, emit) => emit(AdminEventError(e.message)));
    on<AdminEventSearchChanged>(_onSearch);
    on<AdminEventStatusFilterChanged>(_onFilter);
    on<AdminEventFormRequested>(_onFormRequested);
    on<AdminEventCreateRequested>(_onCreate);
    on<AdminEventUpdateRequested>(_onUpdate);
    on<AdminEventDeleteRequested>(_onDelete);
  }

  final AdminRepository _repo;
  final CategoryRepository _categoryRepo;
  StreamSubscription<List<EventModel>>? _subscription;
  List<CategoryModel> _categories = const [];

  Future<void> _onFetch(
      AdminEventFetchRequested e, Emitter<AdminEventState> emit) async {
    emit(const AdminEventLoading());
    await _subscription?.cancel();
    _categories = await _categoryRepo.getCategories();
    _subscription = _repo.watchAllEvents().listen(
          (events) => add(AdminEventsStreamUpdated(events)),
          onError: (Object err) =>
              add(AdminEventsStreamFailed(ErrorMapper.message(err))),
        );
  }

  void _onUpdated(
      AdminEventsStreamUpdated e, Emitter<AdminEventState> emit) {
    final current = state;
    emit(current is AdminEventLoaded
        ? current.copyWith(events: e.events, categories: _categories)
        : AdminEventLoaded(events: e.events, categories: _categories));
  }

  void _onSearch(AdminEventSearchChanged e, Emitter<AdminEventState> emit) {
    final current = state;
    if (current is AdminEventLoaded) emit(current.copyWith(query: e.query));
  }

  void _onFilter(
      AdminEventStatusFilterChanged e, Emitter<AdminEventState> emit) {
    final current = state;
    if (current is! AdminEventLoaded) return;
    emit(e.status == null
        ? current.copyWith(clearFilter: true)
        : current.copyWith(statusFilter: e.status));
  }

  Future<void> _onFormRequested(
      AdminEventFormRequested e, Emitter<AdminEventState> emit) async {
    emit(const AdminEventLoading());
    try {
      final categories = await _categoryRepo.getCategories();
      EventModel? event;
      if (e.eventId != null) {
        event = await _repo.getEvent(e.eventId!);
        if (event == null) {
          emit(const AdminEventError('Event tidak ditemukan.'));
          return;
        }
      }
      emit(AdminEventFormReady(categories: categories, event: event));
    } catch (err) {
      emit(AdminEventError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onCreate(
      AdminEventCreateRequested e, Emitter<AdminEventState> emit) async {
    emit(const AdminEventLoading('Menyimpan acara...'));
    try {
      await _repo.createEvent(
          data: e.data, publish: e.publish, adminUid: e.adminUid);
      emit(AdminEventSuccess(e.publish
          ? 'Acara berhasil dipublikasikan.'
          : 'Acara disimpan sebagai draft (menunggu persetujuan).'));
    } catch (err, stack) {
      debugPrint('[AdminEvent] gagal membuat acara: $err\n$stack');
      emit(AdminEventError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onUpdate(
      AdminEventUpdateRequested e, Emitter<AdminEventState> emit) async {
    emit(const AdminEventLoading('Menyimpan perubahan...'));
    try {
      await _repo.updateEvent(original: e.original, data: e.data);
      emit(const AdminEventSuccess('Perubahan acara disimpan.'));
    } catch (err, stack) {
      debugPrint('[AdminEvent] gagal memperbarui acara: $err\n$stack');
      emit(AdminEventError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onDelete(
      AdminEventDeleteRequested e, Emitter<AdminEventState> emit) async {
    try {
      await _repo.deleteEvent(e.event.eventId);
      _notify(AdminEventSuccess('"${e.event.title}" dihapus.'), emit);
    } catch (err) {
      _notify(AdminEventError(ErrorMapper.message(err)), emit);
    }
  }

  /// Kirim notifikasi sekali pakai (Success/Error) lalu pulihkan daftar.
  /// PENTING: state dibaca SAAT INI, bukan sebelum `await`. Selama menunggu
  /// konfirmasi server, stream Firestore sudah memperbarui daftar; memulihkan
  /// state lama akan memunculkan kembali data yang sudah dihapus.
  void _notify(AdminEventState message, Emitter<AdminEventState> emit) {
    final loaded = state;
    emit(message);
    if (loaded is AdminEventLoaded) emit(loaded);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
