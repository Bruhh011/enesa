import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/submission/submission_bloc.dart';
import '../../bloc/submission/submission_event.dart';
import '../../bloc/submission/submission_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../router/app_routes.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';
import '../../widgets/submission/submission_card.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../data/models/event_model.dart';

class SubmissionStatusPage extends StatelessWidget {
  const SubmissionStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Status Pengajuan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.submissionNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajukan Event'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<SubmissionBloc, SubmissionState>(
        builder: (context, state) {
          if (state is SubmissionLoaded) {
            return MaxWidth(child: _Content(state: state));
          }
          if (state is SubmissionError) {
            return ErrorState(
              message: state.message,
              onRetry: () {
                final auth = context.read<AuthBloc>().state;
                if (auth is AuthAuthenticated) {
                  context
                      .read<SubmissionBloc>()
                      .add(SubmissionFetchRequested(auth.user.uid));
                }
              },
            );
          }
          return const EventListSkeleton();
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});
  final SubmissionLoaded state;

  static const _filters = <(String?, String)>[
    (null, 'Semua'),
    (EventStatus.pending, 'Menunggu'),
    (EventStatus.approved, 'Disetujui'),
    (EventStatus.rejected, 'Ditolak'),
  ];

  @override
  Widget build(BuildContext context) {
    final items = state.filtered;
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            children: [
              for (final f in _filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${f.$2} (${state.count(f.$1)})'),
                    selected: state.statusFilter == f.$1,
                    showCheckmark: false,
                    onSelected: (_) => context
                        .read<SubmissionBloc>()
                        .add(SubmissionFilterChanged(f.$1)),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: state.statusFilter == f.$1
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  title: state.submissions.isEmpty
                      ? 'Belum Ada Pengajuan'
                      : 'Tidak Ada Pengajuan',
                  message: state.submissions.isEmpty
                      ? 'Ajukan event pertama kamu, admin akan memeriksanya.'
                      : 'Tidak ada pengajuan dengan status ini.',
                  icon: Icons.fact_check_outlined,
                )
              : AdaptiveCardList<EventModel>(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  items: items,
                  spacing: 12,
                  itemBuilder: (context, e) {
                    return SubmissionCard(
                      event: e,
                      onTap: e.status == EventStatus.approved
                          ? () => context
                              .push(Routes.eventDetailPath(e.eventId))
                          : null,
                      onEdit: e.status == EventStatus.rejected
                          ? () => context.push(
                              Routes.submissionEditPath(e.eventId))
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
