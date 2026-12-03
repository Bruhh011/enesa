import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';

abstract class SubmissionState extends Equatable {
  const SubmissionState();
  @override
  List<Object?> get props => [];
}

class SubmissionInitial extends SubmissionState {
  const SubmissionInitial();
}

class SubmissionLoading extends SubmissionState {
  const SubmissionLoading([this.message = 'Memuat...']);
  final String message;
  @override
  List<Object?> get props => [message];
}

class SubmissionLoaded extends SubmissionState {
  const SubmissionLoaded({required this.submissions, this.statusFilter});

  final List<EventModel> submissions;
  final String? statusFilter;

  List<EventModel> get filtered => statusFilter == null
      ? submissions
      : submissions.where((e) => e.status == statusFilter).toList();

  int count(String? status) => status == null
      ? submissions.length
      : submissions.where((e) => e.status == status).length;

  SubmissionLoaded copyWith({
    List<EventModel>? submissions,
    String? statusFilter,
    bool clearFilter = false,
  }) {
    return SubmissionLoaded(
      submissions: submissions ?? this.submissions,
      statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
    );
  }

  @override
  List<Object?> get props => [submissions, statusFilter];
}

class SubmissionEditReady extends SubmissionState {
  const SubmissionEditReady(this.event);
  final EventModel event;
  @override
  List<Object?> get props => [event];
}

class SubmissionSuccess extends SubmissionState {
  const SubmissionSuccess(this.title, {this.resubmitted = false});
  final String title;
  final bool resubmitted;
  @override
  List<Object?> get props => [title, resubmitted];
}

class SubmissionError extends SubmissionState {
  const SubmissionError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
