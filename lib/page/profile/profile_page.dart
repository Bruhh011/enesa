import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/user_model.dart';
import '../../router/app_routes.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../widgets/profile/edit_name_dialog.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/profile/change_password_dialog.dart';
import '../../widgets/profile/profile_avatar_editor.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          curr is AuthError ||
          (prev is AuthAuthenticated &&
              curr is AuthAuthenticated &&
              prev.user.fullName != curr.user.fullName),
      listener: (context, state) {
        if (state is AuthError) {
          showErrorDialog(context,
              title: 'Gagal Menyimpan', message: state.message);
        } else {
          showSuccessDialog(context,
              title: 'Profil Diperbarui',
              message: 'Perubahan profil berhasil disimpan.');
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (_, curr) => curr is AuthAuthenticated,
          builder: (context, state) {
            if (state is! AuthAuthenticated) return const SizedBox.shrink();
            return MaxWidth(
              maxWidth: Breakpoints.formMax,
              child: _ProfileContent(user: state.user),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.user});
  final UserModel user;

  Future<void> _editName(BuildContext context) async {
    final bloc = context.read<AuthBloc>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(initialName: user.fullName),
    );
    if (name != null && name != user.fullName) {
      bloc.add(AuthProfileUpdated(fullName: name));
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bloc = context.read<AuthBloc>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu login lagi untuk mengakses E-NESA.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(88, 40),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true) bloc.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Center(child: ProfileAvatarEditor(user: user)),
        const SizedBox(height: 12),
        Text(user.fullName,
            textAlign: TextAlign.center,
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(user.email,
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        _Section(
          title: 'Informasi Akun',
          children: [
            _InfoRow(
              icon: Icons.person_outline_rounded,
              label: user.isOrganizer ? 'Nama Penyelenggara' : 'Nama Lengkap',
              value: user.fullName,
              trailing: IconButton(
                tooltip: 'Ubah nama',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _editName(context),
              ),
            ),
            _InfoRow(
                icon: Icons.mail_outline_rounded,
                label: 'Email',
                value: user.email),
            _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Peran',
                value: user.roleLabel),
            _InfoRow(
              icon: Icons.calendar_month_outlined,
              label: 'Bergabung sejak',
              value: user.createdAt == null
                  ? '-'
                  : AppDateFormat.date(user.createdAt!),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Event Saya',
          children: [
            _ActionTile(
              icon: Icons.add_circle_outline_rounded,
              label: 'Ajukan Event Baru',
              onTap: () => context.push(Routes.submissionNew),
            ),
            _ActionTile(
              icon: Icons.fact_check_outlined,
              label: 'Status Pengajuan',
              onTap: () => context.push(Routes.submissionStatus),
            ),
            _ActionTile(
              icon: Icons.notifications_none_rounded,
              label: 'Notifikasi',
              onTap: () => context.push(Routes.notifications),
            ),
          ],
        ),
        if (user.isOrganizer) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'Penyelenggara',
            children: [
              _ActionTile(
                icon: Icons.storefront_outlined,
                label: 'Lihat Profil Penyelenggara Saya',
                onTap: () =>
                    context.push(Routes.organizerProfilePath(user.uid)),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _Section(
          title: 'Keamanan',
          children: [
            _ActionTile(
              icon: Icons.lock_outline_rounded,
              label: 'Ubah Password',
              onTap: () => promptChangePassword(context),
            ),
          ],
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
            minimumSize: const Size.fromHeight(48),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(title,
                style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(label,
          style: t.labelSmall?.copyWith(color: AppColors.textSecondary)),
      subtitle: Text(value,
          style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
      trailing: trailing,
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(label,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
