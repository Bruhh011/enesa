import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_state.dart';
import '../../bloc/submission/submission_bloc.dart';
import '../../bloc/submission/submission_event.dart';
import '../../bloc/submission/submission_state.dart';
import '../../core/constants/default_categories.dart';
import '../../data/models/category_model.dart';
import '../../data/models/submission_draft.dart';
import '../../router/app_routes.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event_form/event_form.dart';

/// Edit pengajuan yang ditolak lalu kirim ulang sebagai pending.
/// Dibungkus `BlocProvider<SubmissionBloc>` khusus halaman ini (lihat router).
class SubmissionEditPage extends StatefulWidget {
  const SubmissionEditPage({super.key, required this.eventId});
  final String eventId;

  @override
  State<SubmissionEditPage> createState() => _SubmissionEditPageState();
}

class _SubmissionEditPageState extends State<SubmissionEditPage> {
  // Simpan data terakhir agar form tidak hilang saat state berganti
  // (Loading/Error) selama proses simpan.
  SubmissionEditReady? _ready;

  void _retry() {
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated) return;
    context.read<SubmissionBloc>().add(
      SubmissionEditRequested(widget.eventId, auth.user.uid),
    );
  }

  Future<void> _finish() async {
    await showSuccessDialog(
      context,
      title: 'Pengajuan Dikirim Ulang',
      message: 'Perbaikan Anda sedang menunggu pemeriksaan admin.',
    );
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.submissionStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventState = context.watch<EventBloc>().state;
    final auth = context.watch<AuthBloc>().state;
    final List<CategoryModel> categories =
        eventState is EventLoaded && eventState.categories.isNotEmpty
        ? eventState.categories
        : defaultCategories;

    return BlocConsumer<SubmissionBloc, SubmissionState>(
      listener: (context, state) {
        if (state is SubmissionEditReady) {
          setState(() => _ready = state);
        } else if (state is SubmissionSuccess && state.resubmitted) {
          _finish();
        } else if (state is SubmissionError && _ready != null) {
          showErrorDialog(
            context,
            title: 'Gagal Mengajukan Ulang',
            message: state.message,
          );
        }
      },
      builder: (context, state) {
        final ready = state is SubmissionEditReady ? state : _ready;
        return Scaffold(
          appBar: AppBar(title: const Text('Edit Pengajuan')),
          body: ready == null
              ? (state is SubmissionError
                    ? ErrorState(message: state.message, onRetry: _retry)
                    : const Center(child: CircularProgressIndicator()))
              : _buildForm(
                  context,
                  ready,
                  state is SubmissionLoading,
                  categories,
                  auth,
                ),
        );
      },
    );
  }

  Widget _buildForm(
    BuildContext context,
    SubmissionEditReady ready,
    bool saving,
    List<CategoryModel> categories,
    AuthState auth,
  ) {
    final event = ready.event;
    final reason = event.rejectionReason?.trim() ?? '';
    final intro = reason.isEmpty
        ? 'Perbaiki data event, lalu kirim ulang untuk diperiksa admin.'
        : 'Alasan penolakan: $reason\n\nPerbaiki data event, lalu kirim ulang '
              'untuk diperiksa admin.';

    return EventForm(
      key: ValueKey(event.eventId),
      categories: categories,
      initial: event,
      loading: saving,
      fixedOrganizer: auth is AuthAuthenticated ? auth.user.fullName : null,
      submitLabel: 'Ajukan Ulang',
      intro: intro,
      onSubmit: (data) {
        final current = context.read<AuthBloc>().state;
        if (current is! AuthAuthenticated) return;
        context.read<SubmissionBloc>().add(
          SubmissionResubmitRequested(
            original: event,
            draft: SubmissionDraft(
              userId: current.user.uid,
              userRole: current.user.role,
              title: data.title,
              description: data.description,
              categoryId: data.categoryId,
              organizer: data.organizer,
              eventDate: data.eventDate,
              startTime: data.startTime,
              endTime: data.endTime,
              location: data.location,
              quota: data.quota,
              registrationDeadline: data.registrationDeadline,
              registrationUrl: data.registrationUrl,
              posterBytes: data.posterBytes,
            ),
          ),
        );
      },
    );
  }
}
