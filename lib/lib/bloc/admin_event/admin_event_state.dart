import 'package:equatable/equatable.dart';

import '../../data/models/category_model.dart';
import '../../data/models/event_model.dart';

abstract class AdminEventState extends Equatable {
  const AdminEventState();
  @override
  List<Object?> get props => [];
}

class AdminEventInitial extends AdminEventState {
  const AdminEventInitial();
}

class AdminEventLoading extends AdminEventState {
  const AdminEventLoading([this.message = 'Memuat...']);
  final String message;
  @override
  List<Object?> get props => [message];
}

class AdminEventLoaded extends AdminEventState {
  const AdminEventLoaded({
    required this.events,
    required this.categories,
    this.query = '',
    this.statusFilter,
  });

  final List<EventModel> events;
  final List<CategoryModel> categories;
  final String query;
  final String? statusFilter;

  List<EventModel> get filtered {
    final q = query.trim().toLowerCase();
    return events.where((e) {
      final matchStatus = statusFilter == null || e.status == statusFilter;
      final matchQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.organizer.toLowerCase().contains(q);
      return matchStatus && matchQuery;
    }).toList();
  }

  int count(String? status) => status == null
      ? events.length
      : events.where((e) => e.status == status).length;

  String categoryName(String id) {
    for (final c in categories) {
      if (c.categoryId == id) return c.name;
    }
    return 'Umum';
  }

  AdminEventLoaded copyWith({
    List<EventModel>? events,
    List<CategoryModel>? categories,
    String? query,
    String? statusFilter,
    bool clearFilter = false,
  }) {
    return AdminEventLoaded(
      events: events ?? this.events,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
    );
  }

  @override
  List<Object?> get props => [events, categories, query, statusFilter];
}

/// Data siap untuk form tambah/edit (event == null berarti tambah baru).
class AdminEventFormReady extends AdminEventState {
  const AdminEventFormReady({required this.categories, this.event});
  final List<CategoryModel> categories;
  final EventModel? event;
  @override
  List<Object?> get props => [categories, event];
}

class AdminEventSuccess extends AdminEventState {
  const AdminEventSuccess(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class AdminEventError extends AdminEventState {
  const AdminEventError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
