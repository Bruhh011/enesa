import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_model.dart';
import '../../router/app_routes.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../core/utils/cloudinary_url.dart';

/// Brand bar + sapaan pengguna + notifikasi + avatar.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.upcomingCount});
  final int upcomingCount;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final user = context.select<AuthBloc, UserModel?>((bloc) {
      final s = bloc.state;
      return s is AuthAuthenticated ? s.user : null;
    });

    return Column(
      children: [
        Text(AppStrings.appName,
            style: t.titleSmall?.copyWith(
                fontWeight: FontWeight.w800, color: AppColors.primary)),
        Text('Beranda',
            style: t.labelSmall?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${user?.firstName ?? 'Mahasiswa'}! 👋',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    upcomingCount == 0
                        ? 'Belum ada kegiatan mendatang'
                        : 'Ada $upcomingCount kegiatan menarik menunggu',
                    style: t.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            // Notifikasi: pintasan ke status pengajuan event milik pengguna.
            Tooltip(
              message: 'Status pengajuan',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.push(Routes.submissionStatus),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.notifications_none_rounded,
                      size: 22, color: AppColors.textPrimary),
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.go(Routes.profile),
              child: _Avatar(user: user),
            ),
          ],
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});
  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final photo = user?.photoUrl;
    final initial = (user?.fullName.isNotEmpty ?? false)
        ? user!.fullName.characters.first.toUpperCase()
        : 'M';
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.accent.withValues(alpha: 0.25),
      backgroundImage:
          (photo != null && photo.isNotEmpty)
          ? NetworkImage(CloudinaryUrl.avatar(photo, size: 128))
          : null,
      child: (photo != null && photo.isNotEmpty)
          ? null
          : Text(initial,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.primary)),
    );
  }
}
