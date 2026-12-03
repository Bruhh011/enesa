import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/submission/submission_bloc.dart';
import '../../bloc/submission/submission_event.dart';
import '../../bloc/submission/submission_state.dart';
import '../../core/utils/notification_builder.dart';
import '../../router/app_routes.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';
import '../../widgets/notifications/notification_tile.dart';
import '../../data/models/app_notification.dart';

/// Notifikasi in-app diturunkan dari status pengajuan event pengguna.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  void _open(BuildContext context, AppNotification n) {
    switch (n.type) {
      case AppNotificationType.rejected:
        context.push(Routes.submissionEditPath(n.eventId));
        break;
      case AppNotificationType.approved:
      case AppNotificationType.ended:
        context.push(Routes.eventDetailPath(n.eventId));
        break;
      case AppNotificationType.pending:
        context.push(Routes.submissionStatus);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: BlocBuilder<SubmissionBloc, SubmissionState>(
        builder: (context, state) {
          if (state is SubmissionLoaded) {
            final items = NotificationBuilder.fromSubmissions(
              state.submissions,
            );
            if (items.isEmpty) {
              return const EmptyState(
                title: 'Belum Ada Notifikasi',
                message: 'Pembaruan status pengajuan dan acara Anda akan muncul di sini.',
                icon: Icons.notifications_none_rounded,
              );
            }
            return AdaptiveCardList<AppNotification>(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              maxWidth: 720,
              minItemWidth: 720,
              spacing: 10,
              items: items,
              itemBuilder: (context, n) => NotificationTile(
                notification: n,
                onTap: () => _open(context, n),
              ),
            );
          }
          if (state is SubmissionError) {
            return ErrorState(
              message: state.message,
              onRetry: () {
                final auth = context.read<AuthBloc>().state;
                if (auth is AuthAuthenticated) {
                  context.read<SubmissionBloc>().add(
                    SubmissionFetchRequested(auth.user.uid),
                  );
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
