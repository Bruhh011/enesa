import 'dart:async';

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
import 'data/services/push_notification_service.dart';
import 'injection_container.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';

class ENesaApp extends StatefulWidget {
  const ENesaApp({super.key});

  @override
  State<ENesaApp> createState() => _ENesaAppState();
}

class _ENesaAppState extends State<ENesaApp> {
  late final AuthBloc _authBloc = sl<AuthBloc>()
    ..add(const AuthCheckRequested());
  late final GoRouter _router = AppRouter.create(_authBloc);
  late final PushNotificationService _pushNotifications =
      sl<PushNotificationService>();
  StreamSubscription<PushNotificationPayload>? _pushTapSub;
  PushNotificationPayload? _pendingPushTap;
  String? _activeUid; // uid yang stream-nya sedang berjalan

  @override
  void initState() {
    super.initState();
    _pushTapSub = _pushNotifications.onNotificationTap.listen(_onPushTap);
    unawaited(_pushNotifications.initialize());
  }

  @override
  void dispose() {
    _pushTapSub?.cancel();
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  void _onPushTap(PushNotificationPayload payload) {
    final auth = _authBloc.state;
    if (auth is AuthAuthenticated && !auth.user.isAdmin) {
      _openNotificationTarget(payload);
    } else {
      _pendingPushTap = payload;
    }
  }

  void _openPendingPush(AuthAuthenticated auth) {
    final pending = _pendingPushTap;
    if (pending == null) return;
    _pendingPushTap = null;
    if (auth.user.isAdmin) return;
    _openNotificationTarget(pending);
  }

  void _openNotificationTarget(PushNotificationPayload payload) {
    final eventId = payload.eventId;
    switch (payload.type) {
      case 'rejected':
        if (eventId != null) _router.push(Routes.submissionEditPath(eventId));
        break;
      case 'approved':
      case 'ended':
        if (eventId != null) _router.push(Routes.eventDetailPath(eventId));
        break;
      case 'pending':
        _router.push(Routes.submissionStatus);
        break;
    }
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
            _openPendingPush(state);
            if (_activeUid == state.user.uid) return; // mis. update profil
            _activeUid = state.user.uid;
            if (!state.user.isAdmin) {
              context.read<EventBloc>().add(const EventFetchRequested());
              context.read<WishlistBloc>().add(
                WishlistFetchRequested(state.user.uid),
              );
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
