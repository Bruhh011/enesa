import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../page/admin/admin_dashboard_page.dart';
import '../page/admin/admin_event_form_page.dart';
import '../page/admin/admin_profile_page.dart';
import '../page/admin/admin_shell.dart';
import '../page/admin/approval_page.dart';
import '../page/admin/event_management_page.dart';
import '../page/auth/login_page.dart';
import '../page/auth/register_page.dart';
import '../page/auth/splash_page.dart';
import '../bloc/admin_event/admin_event_bloc.dart';
import '../bloc/admin_event/admin_event_event.dart';
import '../bloc/event/event_bloc.dart';
import '../bloc/submission/submission_bloc.dart';
import '../bloc/submission/submission_event.dart';
import '../bloc/event/event_event.dart';
import '../page/event/event_detail_page.dart';
import '../page/event/explore_page.dart';
import '../page/home/home_page.dart';
import '../page/notifications/notifications_page.dart';
import '../page/submission/submission_edit_page.dart';
import '../page/submission/submission_form_page.dart';
import '../page/submission/submission_status_page.dart';
import '../injection_container.dart';
import '../page/profile/profile_page.dart';
import '../page/shell/user_shell.dart';
import '../page/wishlist/wishlist_page.dart';
import 'app_routes.dart';
import 'go_router_refresh_stream.dart';
import '../bloc/profile/profile_bloc.dart';
import '../widgets/profile/profile_feedback_listener.dart';
import '../page/admin/user_management_page.dart';
import '../bloc/organizer/organizer_bloc.dart';
import '../bloc/organizer/organizer_event.dart';
import '../bloc/organizer_profile/organizer_profile_bloc.dart';
import '../bloc/organizer_profile/organizer_profile_event.dart';
import '../page/organizer/organizer_profile_page.dart';
import '../page/organizer/organizers_page.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: Routes.splash,
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) =>
          _redirect(authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(path: Routes.splash, builder: (_, _) => const SplashPage()),
        GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
        GoRoute(
            path: Routes.register, builder: (_, _) => const RegisterPage()),

        // ----- Mahasiswa -----
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              UserShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.explore,
                builder: (_, _) => const ExplorePage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.organizers,
                builder: (_, _) => BlocProvider<OrganizerBloc>(
                  create: (_) => sl<OrganizerBloc>()
                    ..add(const OrganizersFetchRequested()),
                  child: const OrganizersPage(),
                ),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.wishlist,
                builder: (_, _) => const WishlistPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => BlocProvider<ProfileBloc>(
                  create: (_) => sl<ProfileBloc>(),
                  child: const ProfileFeedbackListener(child: ProfilePage()),
                ),
              ),
            ]),
          ],
        ),
        GoRoute(
          path: Routes.eventDetail,
          builder: (_, state) {
            final id = state.pathParameters['id']!;
            return BlocProvider<EventBloc>(
              create: (_) =>
                  sl<EventBloc>()..add(EventDetailRequested(id)),
              child: EventDetailPage(eventId: id),
            );
          },
        ),
        GoRoute(
          path: Routes.notifications,
          builder: (context, _) {
            final auth = context.read<AuthBloc>().state;
            final uid = auth is AuthAuthenticated ? auth.user.uid : '';
            return BlocProvider<SubmissionBloc>(
              create: (_) =>
                  sl<SubmissionBloc>()..add(SubmissionFetchRequested(uid)),
              child: const NotificationsPage(),
            );
          },
        ),
        GoRoute(
          path: Routes.organizerProfile,
          builder: (_, state) {
            final id = state.pathParameters['id']!;
            return BlocProvider<OrganizerProfileBloc>(
              create: (_) => sl<OrganizerProfileBloc>()
                ..add(OrganizerProfileRequested(id)),
              child: OrganizerProfilePage(organizerId: id),
            );
          },
        ),
        GoRoute(
          path: Routes.submissionNew,
          builder: (_, _) => BlocProvider<SubmissionBloc>(
            create: (_) => sl<SubmissionBloc>(),
            child: const SubmissionFormPage(),
          ),
        ),
        GoRoute(
          path: Routes.submissionStatus,
          builder: (context, _) {
            final auth = context.read<AuthBloc>().state;
            final uid = auth is AuthAuthenticated ? auth.user.uid : '';
            return BlocProvider<SubmissionBloc>(
              create: (_) =>
                  sl<SubmissionBloc>()..add(SubmissionFetchRequested(uid)),
              child: const SubmissionStatusPage(),
            );
          },
        ),
        GoRoute(
          path: Routes.submissionEdit,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final auth = context.read<AuthBloc>().state;
            final uid = auth is AuthAuthenticated ? auth.user.uid : '';
            return BlocProvider<SubmissionBloc>(
              create: (_) => sl<SubmissionBloc>()
                ..add(SubmissionEditRequested(id, uid)),
              child: SubmissionEditPage(eventId: id),
            );
          },
        ),

        // ----- Admin -----
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              AdminShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.adminDashboard,
                builder: (_, _) => const AdminDashboardPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.adminApproval,
                builder: (_, _) => const ApprovalPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.adminEvents,
                builder: (_, _) => const EventManagementPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.adminUsers,
                builder: (_, _) => const UserManagementPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.adminProfile,
                builder: (_, _) => BlocProvider<ProfileBloc>(
                  create: (_) => sl<ProfileBloc>(),
                  child:
                      const ProfileFeedbackListener(child: AdminProfilePage()),
                ),
              ),
            ]),
          ],
        ),
        GoRoute(
          path: Routes.adminEventNew,
          builder: (_, _) => BlocProvider<AdminEventBloc>(
            create: (_) =>
                sl<AdminEventBloc>()..add(const AdminEventFormRequested()),
            child: const AdminEventFormPage(),
          ),
        ),
        GoRoute(
          path: Routes.adminEventEdit,
          builder: (_, state) {
            final id = state.pathParameters['id']!;
            return BlocProvider<AdminEventBloc>(
              create: (_) => sl<AdminEventBloc>()
                ..add(AdminEventFormRequested(eventId: id)),
              child: AdminEventFormPage(eventId: id),
            );
          },
        ),
      ],
    );
  }

  static String? _redirect(AuthState auth, String location) {
    final isSplash = location == Routes.splash;
    final isAuthPage = location == Routes.login || location == Routes.register;

    if (auth is AuthInitial) return isSplash ? null : Routes.splash;
    if (auth is AuthLoading) return null;

    if (auth is AuthAuthenticated) {
      final isAdmin = auth.user.isAdmin;
      final home = isAdmin ? Routes.adminDashboard : Routes.home;
      if (isSplash || isAuthPage) return home;
      final inAdminArea = location.startsWith('/admin');
      if (isAdmin && !inAdminArea) return home;
      if (!isAdmin && inAdminArea) return home;
      return null;
    }

    if (auth is AuthUnauthenticated || (auth is AuthError && isSplash)) {
      return isAuthPage ? null : Routes.login;
    }
    return null;
  }
}
