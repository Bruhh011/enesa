import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/common/placeholder_page.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../page/auth/login_page.dart';
import '../page/auth/register_page.dart';
import '../page/auth/splash_page.dart';
import '../bloc/event/event_bloc.dart';
import '../bloc/submission/submission_bloc.dart';
import '../bloc/submission/submission_event.dart';
import '../bloc/event/event_event.dart';
import '../page/event/event_detail_page.dart';
import '../page/event/explore_page.dart';
import '../page/home/home_page.dart';
import '../page/submission/submission_form_page.dart';
import '../page/submission/submission_status_page.dart';
import '../injection_container.dart';
import '../page/profile/profile_page.dart';
import '../page/shell/user_shell.dart';
import '../page/wishlist/wishlist_page.dart';
import 'app_routes.dart';
import 'go_router_refresh_stream.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: Routes.splash,
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) =>
          _redirect(authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(path: Routes.splash, builder: (_, __) => const SplashPage()),
        GoRoute(path: Routes.login, builder: (_, __) => const LoginPage()),
        GoRoute(
            path: Routes.register, builder: (_, __) => const RegisterPage()),

        // ----- Mahasiswa -----
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              UserShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: Routes.home, builder: (_, __) => const HomePage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.explore,
                builder: (_, __) => const ExplorePage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.wishlist,
                builder: (_, __) => const WishlistPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, __) => const ProfilePage(),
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
          path: Routes.submissionNew,
          builder: (_, __) => BlocProvider<SubmissionBloc>(
            create: (_) => sl<SubmissionBloc>(),
            child: const SubmissionFormPage(),
          ),
        ),
        GoRoute(
          path: Routes.submissionStatus,
          builder: (context, __) {
            final auth = context.read<AuthBloc>().state;
            final uid = auth is AuthAuthenticated ? auth.user.uid : '';
            return BlocProvider<SubmissionBloc>(
              create: (_) =>
                  sl<SubmissionBloc>()..add(SubmissionFetchRequested(uid)),
              child: const SubmissionStatusPage(),
            );
          },
        ),

        // ----- Admin (placeholder, dibuat di tahap admin) -----
        GoRoute(
          path: Routes.adminDashboard,
          builder: (_, __) => const PlaceholderPage(
              title: 'Dashboard Admin', showLogout: true),
        ),
        GoRoute(
          path: Routes.adminApproval,
          builder: (_, __) => const PlaceholderPage(title: 'Persetujuan'),
        ),
        GoRoute(
          path: Routes.adminEvents,
          builder: (_, __) => const PlaceholderPage(title: 'Kelola Acara'),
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
