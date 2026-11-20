import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/admin_event/admin_event_bloc.dart';
import '../../bloc/admin_event/admin_event_event.dart';
import '../../bloc/admin_event/admin_event_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/event_model.dart';
import '../../router/app_routes.dart';
import '../../widgets/admin/admin_dialogs.dart';
import '../../widgets/admin/admin_event_tile.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';

class EventManagementPage extends StatelessWidget {
  const EventManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.adminEventNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Acara'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: BlocBuilder<AdminEventBloc, AdminEventState>(
          buildWhen: (prev, curr) => !(prev is AdminEventLoaded &&
              (curr is AdminEventSuccess || curr is AdminEventError)),
          builder: (context, state) {
            if (state is AdminEventLoaded) return _Content(state: state);
            if (state is AdminEventError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context
                    .read<AdminEventBloc>()
                    .add(const AdminEventFetchRequested()),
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
  final AdminEventLoaded state;

  static const _filters = <(String?, String)>[
    (null, 'Semua'),
    (EventStatus.approved, 'Disetujui'),
    (EventStatus.pending, 'Menunggu'),
    (EventStatus.rejected, 'Ditolak'),
  ];

  Future<void> _delete(BuildContext context, EventModel e) async {
    final ok = await confirmDelete(context, e.title);
    if (ok == true && context.mounted) {
      context.read<AdminEventBloc>().add(AdminEventDeleteRequested(e));
    }
  }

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
              Text('Kelola Acara',
                  style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text('Lihat, ubah, dan hapus seluruh acara',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => context
                    .read<AdminEventBloc>()
                    .add(AdminEventSearchChanged(v)),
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
                        .read<AdminEventBloc>()
                        .add(AdminEventStatusFilterChanged(f.$1)),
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
                  title: state.events.isEmpty
                      ? 'Belum Ada Acara'
                      : 'Acara Tidak Ditemukan',
                  message: state.events.isEmpty
                      ? 'Tambahkan acara pertama lewat tombol di bawah.'
                      : 'Coba kata kunci atau filter lain.',
                  icon: Icons.event_busy_outlined,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final e = items[i];
                    return AdminEventTile(
                      event: e,
                      onTap: () =>
                          context.push(Routes.adminEventEditPath(e.eventId)),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Aksi',
                        onSelected: (v) {
                          if (v == 'edit') {
                            context
                                .push(Routes.adminEventEditPath(e.eventId));
                          } else {
                            _delete(context, e);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                              value: 'edit',
                              child: ListTile(
                                  dense: true,
                                  leading: Icon(Icons.edit_outlined),
                                  title: Text('Ubah'))),
                          PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                  dense: true,
                                  leading: Icon(Icons.delete_outline_rounded,
                                      color: AppColors.error),
                                  title: Text('Hapus'))),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
