import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/approval/approval_bloc.dart';
import '../../bloc/approval/approval_event.dart';
import '../../bloc/approval/approval_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/admin/approval_card.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';
import 'admin_actions.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../data/models/event_model.dart';

class ApprovalPage extends StatelessWidget {
  const ApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ApprovalBloc, ApprovalState>(
          // Notifikasi Success/Error ditampilkan via snackbar (AdminShell);
          // daftar yang sudah tampil tidak diganti.
          buildWhen: (prev, curr) => !(prev is ApprovalLoaded &&
              (curr is ApprovalSuccess || curr is ApprovalError)),
          builder: (context, state) {
            if (state is ApprovalLoaded) return _Content(state: state);
            if (state is ApprovalError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context
                    .read<ApprovalBloc>()
                    .add(const ApprovalFetchRequested()),
              );
            }
            return const EventListSkeleton();
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});
  final ApprovalLoaded state;

  static const _filters = <(String?, String)>[
    (EventStatus.pending, 'Menunggu'),
    (EventStatus.approved, 'Disetujui'),
    (EventStatus.rejected, 'Ditolak'),
    (null, 'Semua'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final items = state.filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Persetujuan Acara',
                  style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text('Tinjau dan verifikasi pengajuan kegiatan mahasiswa',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) =>
                    context.read<ApprovalBloc>().add(ApprovalSearchChanged(v)),
                decoration: const InputDecoration(
                  hintText: 'Cari nama acara atau penyelenggara',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (final f in _filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${f.$2} (${state.count(f.$1)})'),
                    selected: state.statusFilter == f.$1,
                    showCheckmark: false,
                    onSelected: (_) => context
                        .read<ApprovalBloc>()
                        .add(ApprovalFilterChanged(f.$1)),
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
                  title: 'Tidak Ada Pengajuan',
                  message: state.query.isNotEmpty
                      ? 'Tidak ada hasil untuk pencarian ini.'
                      : 'Tidak ada pengajuan dengan status ini.',
                  icon: Icons.fact_check_outlined,
                )
              : AdaptiveCardList<EventModel>(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  items: items,
                  spacing: 12,
                  itemBuilder: (context, e) {
                    return ApprovalCard(
                      event: e,
                      categoryName: state.categoryName(e.categoryId),
                      processing: state.processingIds.contains(e.eventId),
                      onTap: () => AdminActions.review(context, e),
                      onApprove: () => AdminActions.approve(context, e),
                      onReject: () => AdminActions.reject(context, e),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
