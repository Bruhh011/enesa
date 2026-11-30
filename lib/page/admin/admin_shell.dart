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
import '../../injection_container.dart';

/// Kerangka navigasi admin: Dashboard, Persetujuan, Kelola Acara, Profil.
/// BLoC admin dibuat di sini dan dibagikan ke seluruh halaman tab.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _snack(BuildContext context, String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : null,
      ));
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
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ApprovalBloc, ApprovalState>(
            listener: (context, state) {
              if (state is ApprovalSuccess) {
                _snack(context, state.message);
              } else if (state is ApprovalError) {
                _snack(context, state.message, error: true);
              }
            },
          ),
          BlocListener<AdminEventBloc, AdminEventState>(
            listener: (context, state) {
              if (state is AdminEventSuccess) {
                _snack(context, state.message);
              } else if (state is AdminEventError) {
                _snack(context, state.message, error: true);
              }
            },
          ),
        ],
        child: Scaffold(
          body: navigationShell,
          bottomNavigationBar: _AdminNavBar(navigationShell: navigationShell),
        ),
      ),
    );
  }
}

class _AdminNavBar extends StatelessWidget {
  const _AdminNavBar({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final pending = context.select<ApprovalBloc, int>((bloc) {
      final s = bloc.state;
      return s is ApprovalLoaded ? s.pendingCount : 0;
    });

    return NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (i) => navigationShell.goBranch(
        i,
        initialLocation: i == navigationShell.currentIndex,
      ),
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard_rounded),
          label: 'Dasbor',
        ),
        NavigationDestination(
          icon: Badge(
            label: Text('$pending'),
            isLabelVisible: pending > 0,
            child: const Icon(Icons.fact_check_outlined),
          ),
          selectedIcon: Badge(
            label: Text('$pending'),
            isLabelVisible: pending > 0,
            child: const Icon(Icons.fact_check),
          ),
          label: 'Persetujuan',
        ),
        const NavigationDestination(
          icon: Icon(Icons.event_note_outlined),
          selectedIcon: Icon(Icons.event_note),
          label: 'Kelola Acara',
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ],
    );
  }
}
