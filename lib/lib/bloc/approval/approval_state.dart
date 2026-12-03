import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/category_model.dart';
import '../../data/models/event_model.dart';

abstract class ApprovalState extends Equatable {
  const ApprovalState();
  @override
  List<Object?> get props => [];
}

class ApprovalInitial extends ApprovalState {
  const ApprovalInitial();
}

class ApprovalLoading extends ApprovalState {
  const ApprovalLoading();
}

class ApprovalLoaded extends ApprovalState {
  const ApprovalLoaded({
    required this.events,
    required this.categories,
    this.query = '',
    this.statusFilter = EventStatus.pending,
    this.processingIds = const {},
  });

  final List<EventModel> events;
  final List<CategoryModel> categories;
  final String query;
  final String? statusFilter;

  /// Event yang sedang diproses (approve/reject) -> tombol menampilkan loading.
  final Set<String> processingIds;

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

  int get pendingCount => count(EventStatus.pending);

  String categoryName(String id) {
    for (final c in categories) {
      if (c.categoryId == id) return c.name;
    }
    return 'Umum';
  }

  ApprovalLoaded copyWith({
    List<EventModel>? events,
    List<CategoryModel>? categories,
    String? query,
    String? statusFilter,
    bool clearFilter = false,
    Set<String>? processingIds,
  }) {
    return ApprovalLoaded(
      events: events ?? this.events,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
      processingIds: processingIds ?? this.processingIds,
    );
  }

  @override
  List<Object?> get props =>
      [events, categories, query, statusFilter, processingIds];
}

class ApprovalSuccess extends ApprovalState {
  const ApprovalSuccess(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ApprovalError extends ApprovalState {
  const ApprovalError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
