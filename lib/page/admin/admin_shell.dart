import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/admin_event/admin_event_bloc.dart';
import '../../bloc/admin_event/admin_event_event.dart';
import '../../bloc/admin_event/admin_event_state.dart';
import '../../bloc/approval/approval_bloc.dart';
import '../../bloc/approval/approval_event.dart';
import '../../bloc/approval/approval_state.dart';
import '../../bloc/dashboard/dashboard_bloc.dart';
import '../../bloc/dashboard/dashboard_event.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../injection_container.dart';
import '../../widgets/common/app_dialog.dart';
import '../../bloc/user_management/user_management_bloc.dart';
import '../../bloc/user_management/user_management_event.dart';
import '../../bloc/user_management/user_management_state.dart';

/// Kerangka navigasi admin: Dashboard, Persetujuan, Kelola Acara, Profil.
/// Layar sempit: bottom navigation. Layar lebar / landscape: NavigationRail.
/// BLoC admin dibuat di sini dan dibagikan ke seluruh halaman tab.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _notify(BuildContext context, String message, {bool error = false}) {
    if (error) {
      showErrorDialog(context, title: 'Gagal', message: message);
    } else {
      showSuccessDialog(context, message: message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardBloc>(
            create: (_) =>
                sl<DashboardBloc>()..add(const DashboardDataRequested())),
        BlocProvider<ApprovalBloc>(
            create: (_) =>
                sl<ApprovalBloc>()..add(const ApprovalFetchRequested())),
        BlocProvider<AdminEventBloc>(
            create: (_) =>
                sl<AdminEventBloc>()..add(const AdminEventFetchRequested())),
        BlocProvider<UserManagementBloc>(
            create: (_) =>
                sl<UserManagementBloc>()..add(const UsersFetchRequested())),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ApprovalBloc, ApprovalState>(
            listener: (context, state) {
              if (state is ApprovalSuccess) {
                _notify(context, state.message);
              } else if (state is ApprovalError) {
                _notify(context, state.message, error: true);
              }
            },
          ),
          BlocListener<AdminEventBloc, AdminEventState>(
            listener: (context, state) {
              if (state is AdminEventSuccess) {
                _notify(context, state.message);
              } else if (state is AdminEventError) {
                _notify(context, state.message, error: true);
              }
            },
          ),
          BlocListener<UserManagementBloc, UserManagementState>(
            listener: (context, state) {
              if (state is UserManagementSuccess) {
                _notify(context, state.message);
              } else if (state is UserManagementError) {
                _notify(context, state.message, error: true);
              }
            },
          ),
        ],
        child: _AdminScaffold(navigationShell: navigationShell),
      ),
    );
  }
}

class _AdminScaffold extends StatelessWidget {
  const _AdminScaffold({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _select(int i) => navigationShell.goBranch(
        i,
        initialLocation: i == navigationShell.currentIndex,
      );

  Widget _icon(IconData icon, int pending, {bool badge = false}) {
    final w = Icon(icon);
    if (!badge) return w;
    return Badge(
      label: Text('$pending'),
      isLabelVisible: pending > 0,
      child: w,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = context.select<ApprovalBloc, int>((bloc) {
      final s = bloc.state;
      return s is ApprovalLoaded ? s.pendingCount : 0;
    });
    final useRail = context.useRail;
    final expanded = context.isExpanded;

    // (label, ikon, ikon terpilih, pakai badge pending)
    final items = <(String, IconData, IconData, bool)>[
      ('Dasbor', Icons.dashboard_outlined, Icons.dashboard_rounded, false),
      ('Persetujuan', Icons.fact_check_outlined, Icons.fact_check, true),
      ('Kelola Acara', Icons.event_note_outlined, Icons.event_note, false),
      ('Pengguna', Icons.people_outline_rounded, Icons.people_rounded, false),
      ('Profil', Icons.person_outline_rounded, Icons.person_rounded, false),
    ];

    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Breakpoints.contentMax),
        child: navigationShell,
      ),
    );

    return Scaffold(
      body: useRail
          ? Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    backgroundColor: Colors.white,
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _select,
                    extended: expanded,
                    labelType: expanded
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    leading: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Icon(Icons.admin_panel_settings_outlined,
                          color: AppColors.primary),
                    ),
                    destinations: [
                      for (final it in items)
                        NavigationRailDestination(
                          icon: _icon(it.$2, pending, badge: it.$4),
                          selectedIcon: _icon(it.$3, pending, badge: it.$4),
                          label: Text(it.$1),
                        ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _select,
              destinations: [
                for (final it in items)
                  NavigationDestination(
                    icon: _icon(it.$2, pending, badge: it.$4),
                    selectedIcon: _icon(it.$3, pending, badge: it.$4),
                    label: it.$1,
                  ),
              ],
            ),
    );
  }
}
