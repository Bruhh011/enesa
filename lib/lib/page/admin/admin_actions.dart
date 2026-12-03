import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/approval/approval_bloc.dart';
import '../../bloc/approval/approval_event.dart';
import '../../bloc/approval/approval_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../data/models/event_model.dart';
import '../../widgets/admin/admin_dialogs.dart';
import '../../widgets/admin/review_sheet.dart';

/// Alur UI untuk approve / reject / review. Logika bisnis tetap di ApprovalBloc.
class AdminActions {
  AdminActions._();

  static String? _uid(BuildContext context) {
    final s = context.read<AuthBloc>().state;
    return s is AuthAuthenticated ? s.user.uid : null;
  }

  static String categoryName(BuildContext context, String categoryId) {
    final s = context.read<ApprovalBloc>().state;
    return s is ApprovalLoaded ? s.categoryName(categoryId) : 'Umum';
  }

  static Future<void> approve(BuildContext context, EventModel event) async {
    final ok = await confirmApprove(context, event.title);
    if (ok != true || !context.mounted) return;
    final uid = _uid(context);
    if (uid == null) return;
    context
        .read<ApprovalBloc>()
        .add(ApprovalApproveRequested(event: event, adminUid: uid));
  }

  static Future<void> reject(BuildContext context, EventModel event) async {
    final reason = await askRejectReason(context, event.title);
    if (reason == null || !context.mounted) return;
    final uid = _uid(context);
    if (uid == null) return;
    context.read<ApprovalBloc>().add(
        ApprovalRejectRequested(event: event, adminUid: uid, reason: reason));
  }

  static Future<void> review(BuildContext context, EventModel event) async {
    final action = await showReviewSheet(
      context,
      event: event,
      categoryName: categoryName(context, event.categoryId),
    );
    if (action == null || !context.mounted) return;
    if (action == ReviewAction.approve) {
      await approve(context, event);
    } else {
      await reject(context, event);
    }
  }
}
