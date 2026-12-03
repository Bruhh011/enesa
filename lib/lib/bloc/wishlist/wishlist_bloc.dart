import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/event_model.dart';
import '../../data/models/wishlist_model.dart';
import '../../data/repositories/event_repository.dart';
import '../../data/repositories/wishlist_repository.dart';
import 'wishlist_event.dart';
import 'wishlist_state.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  WishlistBloc({
    required WishlistRepository wishlistRepository,
    required EventRepository eventRepository,
  })  : _repo = wishlistRepository,
        _eventRepo = eventRepository,
        super(const WishlistInitial()) {
    on<WishlistFetchRequested>(_onFetch);
    // restartable: snapshot terbaru selalu menang, tidak antre di belakang fetch.
    on<WishlistStreamUpdated>(_onStreamUpdated, transformer: restartable());
    on<WishlistStreamFailed>((e, emit) => emit(WishlistError(e.message)));
    on<WishlistAddRequested>(_onAdd);
    on<WishlistRemoveRequested>(_onRemove);
    on<WishlistReset>(_onReset);
  }

  final WishlistRepository _repo;
  final EventRepository _eventRepo;
  StreamSubscription<List<WishlistModel>>? _subscription;
  Timer? _midnightRefresh;
  final Map<String, EventModel> _eventCache = {};

  List<EventModel> _eventsFor(List<WishlistModel> items) => items
      .map((i) => _eventCache[i.eventId])
      .whereType<EventModel>()
      .where((e) => !e.hasEnded)
      .toList();

  Future<void> _onFetch(
      WishlistFetchRequested e, Emitter<WishlistState> emit) async {
    emit(const WishlistLoading());
    await _subscription?.cancel();
    _eventCache.clear();
    _subscription = _repo.watchWishlist(e.userId).listen(
          (items) => add(WishlistStreamUpdated(items)),
          onError: (Object err) =>
              add(WishlistStreamFailed(ErrorMapper.message(err))),
        );
    _scheduleMidnightRefresh(e.userId);
  }

  /// Buang event yang lewat masa tepat setelah tengah malam tanpa menunggu
  /// perubahan data wishlist di Firestore.
  void _scheduleMidnightRefresh(String userId) {
    _midnightRefresh?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 1);
    _midnightRefresh = Timer(next.difference(now), () {
      if (!isClosed) add(WishlistFetchRequested(userId));
    });
  }

  Future<void> _onStreamUpdated(
      WishlistStreamUpdated e, Emitter<WishlistState> emit) async {
    final missing = e.items
        .map((i) => i.eventId)
        .where((id) => !_eventCache.containsKey(id))
        .toList();

    // Fase 1: tampilkan segera (ikon hati hanya butuh daftar id).
    emit(WishlistLoaded(
      items: e.items,
      events: _eventsFor(e.items),
      resolving: missing.isNotEmpty,
    ));
    if (missing.isEmpty) return;

    // Fase 2: lengkapi detail event yang belum ada di cache.
    try {
      final fetched = await _eventRepo.getEventsByIds(missing);
      for (final ev in fetched) {
        _eventCache[ev.eventId] = ev;
      }
      emit(WishlistLoaded(items: e.items, events: _eventsFor(e.items)));
    } catch (err) {
      emit(WishlistError(ErrorMapper.message(err)));
      emit(WishlistLoaded(items: e.items, events: _eventsFor(e.items)));
    }
  }

  /// Optimistik: UI berubah seketika, server menyusul; dibatalkan bila gagal.
  Future<void> _onAdd(
      WishlistAddRequested e, Emitter<WishlistState> emit) async {
    final previous = state;
    if (previous is WishlistLoaded && !previous.contains(e.eventId)) {
      if (e.event != null) _eventCache[e.eventId] = e.event!;
      final items = [
        WishlistModel(
            eventId: e.eventId, userId: e.userId, addedAt: DateTime.now()),
        ...previous.items,
      ];
      emit(WishlistLoaded(
        items: items,
        events: _eventsFor(items),
        resolving: !_eventCache.containsKey(e.eventId),
      ));
    }
    try {
      await _repo.add(e.userId, e.eventId);
    } catch (err) {
      emit(WishlistError(ErrorMapper.message(err)));
      if (previous is WishlistLoaded) emit(previous);
    }
  }

  Future<void> _onRemove(
      WishlistRemoveRequested e, Emitter<WishlistState> emit) async {
    final previous = state;
    if (previous is WishlistLoaded) {
      final items =
          previous.items.where((i) => i.eventId != e.eventId).toList();
      emit(WishlistLoaded(items: items, events: _eventsFor(items)));
    }
    try {
      await _repo.remove(e.userId, e.eventId);
    } catch (err) {
      emit(WishlistError(ErrorMapper.message(err)));
      if (previous is WishlistLoaded) emit(previous);
    }
  }

  Future<void> _onReset(
      WishlistReset e, Emitter<WishlistState> emit) async {
    _midnightRefresh?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    _eventCache.clear();
    emit(const WishlistInitial());
  }

  @override
  Future<void> close() async {
    _midnightRefresh?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
