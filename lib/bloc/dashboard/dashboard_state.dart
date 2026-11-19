import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.total,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.recentPending,
    required this.latestEvents,
  });

  final int total;
  final int pending;
  final int approved;
  final int rejected;
  final List<EventModel> recentPending;
  final List<EventModel> latestEvents;

  /// Rasio disetujui dari seluruh pengajuan yang sudah diperiksa.
  double? get approvalRate {
    final reviewed = approved + rejected;
    return reviewed == 0 ? null : approved / reviewed;
  }

  @override
  List<Object?> get props =>
      [total, pending, approved, rejected, recentPending, latestEvents];
}

class DashboardError extends DashboardState {
  const DashboardError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
