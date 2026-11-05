import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/event/event_bloc.dart';
import 'bloc/event/event_event.dart';
import 'bloc/wishlist/wishlist_bloc.dart';
import 'bloc/wishlist/wishlist_event.dart';
import 'injection_container.dart';
import 'router/app_router.dart';

class ENesaApp extends StatefulWidget {
  const ENesaApp({super.key});

  @override
  State<ENesaApp> createState() => _ENesaAppState();
}

class _ENesaAppState extends State<ENesaApp> {
  late final AuthBloc _authBloc = sl<AuthBloc>()
    ..add(const AuthCheckRequested());
  late final GoRouter _router = AppRouter.create(_authBloc);
  String? _activeUid; // uid yang stream-nya sedang berjalan

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<EventBloc>(create: (_) => sl<EventBloc>()),
        BlocProvider<WishlistBloc>(create: (_) => sl<WishlistBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        // Mulai/hentikan stream Firestore mengikuti sesi login.
        listenWhen: (prev, curr) =>
            curr is AuthAuthenticated || curr is AuthUnauthenticated,
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            if (_activeUid == state.user.uid) return; // mis. update profil
            _activeUid = state.user.uid;
            if (!state.user.isAdmin) {
              context.read<EventBloc>().add(const EventFetchRequested());
              context
                  .read<WishlistBloc>()
                  .add(WishlistFetchRequested(state.user.uid));
            }
          } else {
            _activeUid = null;
            context.read<EventBloc>().add(const EventReset());
            context.read<WishlistBloc>().add(const WishlistReset());
          }
        },
        child: MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          // Lokalisasi Indonesia untuk date/time picker & widget Material.
          locale: const Locale('id', 'ID'),
          supportedLocales: const [Locale('id', 'ID'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _router,
        ),
      ),
    );
  }
}
