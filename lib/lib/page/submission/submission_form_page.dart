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
import '../../widgets/event_form/event_form.dart';
import '../../widgets/common/app_dialog.dart';
import '../../core/constants/app_constants.dart';

class SubmissionFormPage extends StatelessWidget {
  const SubmissionFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final eventState = context.watch<EventBloc>().state;
    final auth = context.watch<AuthBloc>().state;
    final isStudent =
        auth is AuthAuthenticated && auth.user.role == UserRole.user;
    final List<CategoryModel> categories =
        eventState is EventLoaded && eventState.categories.isNotEmpty
            ? eventState.categories
            : defaultCategories;

    return BlocConsumer<SubmissionBloc, SubmissionState>(
      listener: (context, state) {
        if (state is SubmissionSuccess) {
          _showSuccessThenGo(context);
        } else if (state is SubmissionError) {
          showErrorDialog(context,
              title: 'Pengajuan Gagal', message: state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ajukan Event')),
          body: EventForm(
            categories: categories,
            loading: state is SubmissionLoading,
            fixedOrganizer: auth is AuthAuthenticated ? auth.user.fullName : null,
            submitLabel: 'Kirim Pengajuan',
            intro: 'Isi informasi event dengan lengkap. Event akan tampil '
                'setelah disetujui admin.'
                '${isStudent ? ' Akun mahasiswa dapat memiliki maksimal ${AppLimits.maxPendingForStudent} pengajuan yang menunggu pemeriksaan sekaligus.' : ''}',
            onSubmit: (data) {
              final auth = context.read<AuthBloc>().state;
              if (auth is! AuthAuthenticated) return;
              context.read<SubmissionBloc>().add(SubmissionCreateRequested(
                    SubmissionDraft(
                      userId: auth.user.uid,
                      userRole: auth.user.role,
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
                      posterBytes: data.posterBytes!,
                    ),
                  ));
            },
          ),
        );
      },
    );
  }
}

Future<void> _showSuccessThenGo(BuildContext context) async {
  await showSuccessDialog(
    context,
    title: 'Pengajuan Terkirim',
    message: 'Pengajuan Anda sedang menunggu pemeriksaan admin.',
  );
  if (context.mounted) context.pushReplacement(Routes.submissionStatus);
}
