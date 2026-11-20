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
import '../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';
import '../../data/models/submission_draft.dart';
import '../../router/app_routes.dart';
import '../../widgets/event_form/event_form.dart';

class SubmissionFormPage extends StatelessWidget {
  const SubmissionFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final eventState = context.watch<EventBloc>().state;
    final List<CategoryModel> categories =
        eventState is EventLoaded && eventState.categories.isNotEmpty
            ? eventState.categories
            : defaultCategories;

    return BlocConsumer<SubmissionBloc, SubmissionState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
        if (state is SubmissionSuccess) {
          messenger.showSnackBar(const SnackBar(
              content:
                  Text('Pengajuan terkirim! Menunggu pemeriksaan admin.')));
          context.pushReplacement(Routes.submissionStatus);
        } else if (state is SubmissionError) {
          messenger.showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
          ));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Ajukan Event')),
          body: EventForm(
            categories: categories,
            loading: state is SubmissionLoading,
            submitLabel: 'Kirim Pengajuan',
            intro: 'Isi informasi event dengan lengkap. Event akan tampil '
                'setelah disetujui admin.',
            onSubmit: (data) {
              final auth = context.read<AuthBloc>().state;
              if (auth is! AuthAuthenticated) return;
              context.read<SubmissionBloc>().add(SubmissionCreateRequested(
                    SubmissionDraft(
                      userId: auth.user.uid,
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
