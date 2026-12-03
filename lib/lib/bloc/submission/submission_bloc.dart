import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/error_mapper.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/submission_repository.dart';
import 'submission_event.dart';
import 'submission_state.dart';

/// Dipakai dengan DUA instance terpisah: satu untuk form pengajuan
/// (Create -> Loading/Success/Error) dan satu untuk halaman status
/// (Fetch -> Loaded realtime).
class SubmissionBloc extends Bloc<SubmissionEvent, SubmissionState> {
  SubmissionBloc({required SubmissionRepository submissionRepository})
      : _repo = submissionRepository,
        super(const SubmissionInitial()) {
    on<SubmissionCreateRequested>(_onCreate);
    on<SubmissionFetchRequested>(_onFetch);
    on<SubmissionEditRequested>(_onEdit);
    on<SubmissionResubmitRequested>(_onResubmit);
    on<SubmissionStatusUpdated>(_onStatusUpdated);
    on<SubmissionStreamFailed>((e, emit) => emit(SubmissionError(e.message)));
    on<SubmissionFilterChanged>(_onFilterChanged);
  }

  final SubmissionRepository _repo;
  StreamSubscription<List<EventModel>>? _subscription;

  Future<void> _onCreate(
      SubmissionCreateRequested e, Emitter<SubmissionState> emit) async {
    emit(const SubmissionLoading('Mengunggah poster & mengirim pengajuan...'));
    try {
      final event = await _repo.submitEvent(e.draft);
      emit(SubmissionSuccess(event.title));
    } catch (err, stack) {
      debugPrint('[Submission] gagal mengirim pengajuan: $err\n$stack');
      emit(SubmissionError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onEdit(
      SubmissionEditRequested e, Emitter<SubmissionState> emit) async {
    emit(const SubmissionLoading('Memuat pengajuan...'));
    try {
      final event =
          await _repo.getOwnSubmission(eventId: e.eventId, userId: e.userId);
      if (event == null) {
        emit(const SubmissionError(
            'Pengajuan tidak ditemukan atau bukan milik Anda.'));
        return;
      }
      if (event.status != EventStatus.rejected) {
        emit(const SubmissionError(
            'Hanya pengajuan yang ditolak yang dapat diajukan ulang.'));
        return;
      }
      emit(SubmissionEditReady(event));
    } catch (err, stack) {
      debugPrint('[Submission] gagal memuat pengajuan: $err\n$stack');
      emit(SubmissionError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onResubmit(
      SubmissionResubmitRequested e, Emitter<SubmissionState> emit) async {
    emit(const SubmissionLoading(
        'Mengunggah poster & mengirim ulang pengajuan...'));
    try {
      await _repo.resubmitEvent(original: e.original, draft: e.draft);
      emit(SubmissionSuccess(e.draft.title.trim(), resubmitted: true));
    } catch (err, stack) {
      debugPrint('[Submission] gagal mengajukan ulang: $err\n$stack');
      emit(SubmissionError(ErrorMapper.message(err)));
    }
  }

  Future<void> _onFetch(
      SubmissionFetchRequested e, Emitter<SubmissionState> emit) async {
    emit(const SubmissionLoading());
    await _subscription?.cancel();
    if (e.userId.isEmpty) {
      emit(const SubmissionError('Sesi tidak valid. Silakan login ulang.'));
      return;
    }
    _subscription = _repo.watchMySubmissions(e.userId).listen(
          (list) => add(SubmissionStatusUpdated(list)),
          onError: (Object err) =>
              add(SubmissionStreamFailed(ErrorMapper.message(err))),
        );
  }

  void _onStatusUpdated(
      SubmissionStatusUpdated e, Emitter<SubmissionState> emit) {
    final current = state;
    emit(current is SubmissionLoaded
        ? current.copyWith(submissions: e.submissions)
        : SubmissionLoaded(submissions: e.submissions));
  }

  void _onFilterChanged(
      SubmissionFilterChanged e, Emitter<SubmissionState> emit) {
    final current = state;
    if (current is! SubmissionLoaded) return;
    emit(e.status == null
        ? current.copyWith(clearFilter: true)
        : current.copyWith(statusFilter: e.status));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
