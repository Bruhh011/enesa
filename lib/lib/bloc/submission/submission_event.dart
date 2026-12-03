import 'package:equatable/equatable.dart';

import '../../data/models/event_model.dart';
import '../../data/models/submission_draft.dart';

abstract class SubmissionEvent extends Equatable {
  const SubmissionEvent();
  @override
  List<Object?> get props => [];
}

class SubmissionCreateRequested extends SubmissionEvent {
  const SubmissionCreateRequested(this.draft);
  final SubmissionDraft draft;
  @override
  List<Object?> get props => [draft];
}

class SubmissionFetchRequested extends SubmissionEvent {
  const SubmissionFetchRequested(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

/// Muat satu pengajuan milik [userId] untuk mode edit/ajukan ulang.
class SubmissionEditRequested extends SubmissionEvent {
  const SubmissionEditRequested(this.eventId, this.userId);
  final String eventId;
  final String userId;
  @override
  List<Object?> get props => [eventId, userId];
}

class SubmissionResubmitRequested extends SubmissionEvent {
  const SubmissionResubmitRequested({
    required this.original,
    required this.draft,
  });
  final EventModel original;
  final SubmissionDraft draft;
  @override
  List<Object?> get props => [original, draft];
}

/// `status == null` berarti semua status.
class SubmissionFilterChanged extends SubmissionEvent {
  const SubmissionFilterChanged(this.status);
  final String? status;
  @override
  List<Object?> get props => [status];
}

/// Event internal dari stream Firestore.
class SubmissionStatusUpdated extends SubmissionEvent {
  const SubmissionStatusUpdated(this.submissions);
  final List<EventModel> submissions;
  @override
  List<Object?> get props => [submissions];
}

class SubmissionStreamFailed extends SubmissionEvent {
  const SubmissionStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
