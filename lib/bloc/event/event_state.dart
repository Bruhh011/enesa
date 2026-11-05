import 'package:equatable/equatable.dart';

import '../../data/models/category_model.dart';
import '../../data/models/event_model.dart';

enum EventSort { nearest, newest }

abstract class EventState extends Equatable {
  const EventState();
  @override
  List<Object?> get props => [];
}

class EventInitial extends EventState {
  const EventInitial();
}

class EventLoading extends EventState {
  const EventLoading();
}

class EventLoaded extends EventState {
  const EventLoaded({
    required this.events,
    required this.categories,
    this.query = '',
    this.selectedCategoryId,
    this.sort = EventSort.nearest,
  });

  final List<EventModel> events;
  final List<CategoryModel> categories;
  final String query;
  final String? selectedCategoryId;
  final EventSort sort;

  EventLoaded copyWith({
    List<EventModel>? events,
    List<CategoryModel>? categories,
    String? query,
    String? selectedCategoryId,
    bool clearCategory = false,
    EventSort? sort,
  }) {
    return EventLoaded(
      events: events ?? this.events,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      selectedCategoryId:
          clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      sort: sort ?? this.sort,
    );
  }

  /// Event yang belum lewat, urut dari yang terdekat.
  List<EventModel> get upcomingEvents {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return events.where((e) => !e.eventDate.isBefore(today)).toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
  }

  /// Event yang paling baru dipublikasikan.
  List<EventModel> get latestEvents {
    final list = [...events]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.take(6).toList();
  }

  EventModel? get featuredEvent {
    final upcoming = upcomingEvents;
    if (upcoming.isEmpty) return null;
    return upcoming.firstWhere((e) => e.isRegistrationOpen,
        orElse: () => upcoming.first);
  }

  /// Hasil setelah search + filter kategori + sorting (halaman Jelajahi).
  List<EventModel> get filteredEvents {
    final q = query.trim().toLowerCase();
    final result = events.where((e) {
      final matchCategory =
          selectedCategoryId == null || e.categoryId == selectedCategoryId;
      final matchQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.organizer.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();
    result.sort(sort == EventSort.nearest
        ? (a, b) => a.eventDate.compareTo(b.eventDate)
        : (a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  String categoryName(String categoryId) {
    for (final c in categories) {
      if (c.categoryId == categoryId) return c.name;
    }
    return 'Umum';
  }

  @override
  List<Object?> get props =>
      [events, categories, query, selectedCategoryId, sort];
}

class EventDetailLoaded extends EventState {
  const EventDetailLoaded(this.event, {this.categoryName = 'Umum'});
  final EventModel event;
  final String categoryName;
  @override
  List<Object?> get props => [event, categoryName];
}

class EventError extends EventState {
  const EventError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
