import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_event.dart';
import '../../bloc/dashboard/dashboard_state.dart';
import '../../core/theme/app_colors.dart';
import '../../router/app_routes.dart';
import '../../widgets/admin/admin_event_tile.dart';
import '../../widgets/admin/stat_card.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';
import '../../widgets/home/section_header.dart';
import 'admin_actions.dart';
import '../../widgets/common/adaptive_layout.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoaded) return _Content(state: state);
            if (state is DashboardError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context
                    .read<DashboardBloc>()
                    .add(const DashboardDataRequested()),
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
  final DashboardLoaded state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final name = context.select<AuthBloc, String>((bloc) {
      final s = bloc.state;
      return s is AuthAuthenticated ? s.user.fullName : 'Admin';
    });
    final rate = state.approvalRate;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        // Sapaan
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selamat Datang,',
                  style: t.bodyMedium?.copyWith(color: Colors.white70)),
              Text(name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleLarge?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                'Pantau pengajuan, verifikasi kelayakan, dan kelola agenda '
                'kegiatan UNESA secara real-time.',
                style: t.bodySmall?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Statistik (data aktual Firestore)
        _StatGrid(
          children: [
            StatCard(
              icon: Icons.event_outlined,
              label: 'Total Seluruh Acara',
              value: state.total,
              color: AppColors.secondary,
              onTap: () => context.go(Routes.adminEvents),
            ),
            StatCard(
              icon: Icons.hourglass_top_rounded,
              label: 'Menunggu Persetujuan',
              value: state.pending,
              color: const Color(0xFFD97706),
              hint: state.pending > 0 ? 'Perlu Tindakan' : null,
              onTap: () => context.go(Routes.adminApproval),
            ),
            StatCard(
              icon: Icons.check_circle_outline,
              label: 'Acara Disetujui',
              value: state.approved,
              color: AppColors.success,
              hint: 'Tampil di Mahasiswa',
              onTap: () => context.go(Routes.adminEvents),
            ),
            StatCard(
              icon: Icons.cancel_outlined,
              label: 'Acara Ditolak',
              value: state.rejected,
              color: AppColors.error,
              onTap: () => context.go(Routes.adminEvents),
            ),
          ],
        ),
        if (rate != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Rasio persetujuan pengajuan',
                          style: t.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    Text('${(rate * 100).round()}%',
                        style: t.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.success)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: rate,
                    minHeight: 8,
                    color: AppColors.success,
                    backgroundColor: AppColors.error.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),

        // Pengajuan terbaru
        SectionHeader(
          title: 'Pengajuan Terbaru',
          subtitle: 'Menunggu verifikasi dan tindakan Anda',
          actionLabel: 'Lihat Semua (${state.pending})',
          onAction: () => context.go(Routes.adminApproval),
        ),
        const SizedBox(height: 10),
        if (state.recentPending.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text('Tidak ada pengajuan yang menunggu. 🎉',
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          )
        else
          AdaptiveWrap(
            spacing: 10,
            minItemWidth: 380,
            children: [
              for (final e in state.recentPending)
                AdminEventTile(
                  event: e,
                  onTap: () => AdminActions.review(context, e),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
            ],
          ),
        const SizedBox(height: 10),

        // Aksi cepat
        Text('Aksi Cepat Admin',
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        AdaptiveWrap(
          spacing: 10,
          minItemWidth: 320,
          maxColumns: 2,
          children: [
            FilledButton.icon(
              onPressed: () => context.go(Routes.adminApproval),
              icon: const Icon(Icons.fact_check_outlined, size: 18),
              label: const Text('Buka Halaman Persetujuan'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push(Routes.adminEventNew),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text('Tambah Acara Baru Langsung'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Event terbaru
        SectionHeader(
          title: 'Event Terbaru',
          actionLabel: 'Kelola',
          onAction: () => context.go(Routes.adminEvents),
        ),
        const SizedBox(height: 10),
        if (state.latestEvents.isEmpty)
          Text('Belum ada event.',
              style: t.bodyMedium?.copyWith(color: AppColors.textSecondary))
        else
          AdaptiveWrap(
            spacing: 10,
            minItemWidth: 380,
            children: [
              for (final e in state.latestEvents)
                AdminEventTile(
                  event: e,
                  onTap: () =>
                      context.push(Routes.adminEventEditPath(e.eventId)),
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                ),
            ],
          ),
      ],
    );
  }
}

/// Kartu statistik: 2 kolom di ponsel, 4 kolom bila ruang cukup lebar.
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cols = constraints.maxWidth >= 640 ? 4 : 2;
      return GridView.count(
        crossAxisCount: cols,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: cols == 4 ? 1.15 : 1.0,
        children: children,
      );
    });
  }
}
