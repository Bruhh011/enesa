import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/event_repository.dart';
import 'event_event.dart';
import 'event_state.dart';

class EventBloc extends Bloc<EventEvent, EventState> {
  EventBloc({
    required EventRepository eventRepository,
    required CategoryRepository categoryRepository,
  })  : _eventRepo = eventRepository,
        _categoryRepo = categoryRepository,
        super(const EventInitial()) {
    on<EventFetchRequested>(_onFetch);
    on<EventsStreamUpdated>(_onStreamUpdated);
    on<EventsStreamFailed>((e, emit) => emit(EventError(e.message)));
    on<EventSearchRequested>(_onSearch);
    on<EventCategoryFilterChanged>(_onCategoryChanged);
    on<EventSortChanged>(_onSortChanged);
    on<EventDetailRequested>(_onDetail);
    on<EventReset>(_onReset);
  }

  final EventRepository _eventRepo;
  final CategoryRepository _categoryRepo;
  StreamSubscription<List<EventModel>>? _subscription;
  Timer? _midnightRefresh;
  List<CategoryModel> _categories = const [];

  Future<void> _onFetch(
      EventFetchRequested event, Emitter<EventState> emit) async {
    emit(const EventLoading());
    await _subscription?.cancel();
    _categories = await _categoryRepo.getCategories();
    _subscription = _eventRepo.watchApprovedEvents().listen(
          (events) => add(EventsStreamUpdated(events)),
          onError: (Object e) =>
              add(EventsStreamFailed(ErrorMapper.message(e))),
        );
    _scheduleMidnightRefresh();
  }

  /// Muat ulang daftar tepat setelah tengah malam agar event yang baru lewat
  /// masa langsung ditarik dari tampilan publik saat aplikasi tetap terbuka.
  void _scheduleMidnightRefresh() {
    _midnightRefresh?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 1);
    _midnightRefresh = Timer(next.difference(now), () {
      if (!isClosed) add(const EventFetchRequested());
    });
  }

  void _onStreamUpdated(EventsStreamUpdated e, Emitter<EventState> emit) {
    final current = state;
    if (current is EventLoaded) {
      emit(current.copyWith(events: e.events, categories: _categories));
    } else {
      emit(EventLoaded(events: e.events, categories: _categories));
    }
  }

  void _onSearch(EventSearchRequested e, Emitter<EventState> emit) {
    final current = state;
    if (current is EventLoaded) emit(current.copyWith(query: e.query));
  }

  void _onCategoryChanged(
      EventCategoryFilterChanged e, Emitter<EventState> emit) {
    final current = state;
    if (current is! EventLoaded) return;
    emit(e.categoryId == null
        ? current.copyWith(clearCategory: true)
        : current.copyWith(selectedCategoryId: e.categoryId));
  }

  void _onSortChanged(EventSortChanged e, Emitter<EventState> emit) {
    final current = state;
    if (current is EventLoaded) emit(current.copyWith(sort: e.sort));
  }

  /// Dipakai oleh instance EventBloc terpisah di halaman detail.
  Future<void> _onDetail(
      EventDetailRequested e, Emitter<EventState> emit) async {
    emit(const EventLoading());
    try {
      final event = await _eventRepo.getEventById(e.eventId);
      if (event == null) {
        emit(const EventError('Event tidak ditemukan.'));
        return;
      }
      final categories = await _categoryRepo.getCategories();
      final name = categories
          .where((c) => c.categoryId == event.categoryId)
          .map((c) => c.name)
          .firstOrNull;
      emit(EventDetailLoaded(event, categoryName: name ?? 'Umum'));
    } catch (err) {
      emit(EventError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onReset(EventReset e, Emitter<EventState> emit) async {
    _midnightRefresh?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    emit(const EventInitial());
  }

  @override
  Future<void> close() async {
    _midnightRefresh?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
