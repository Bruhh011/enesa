import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/user_management/user_management_bloc.dart';
import '../../bloc/user_management/user_management_event.dart';
import '../../bloc/user_management/user_management_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cloudinary_url.dart';
import '../../core/utils/validators.dart';
import '../../data/models/user_model.dart';
import '../../widgets/auth/password_field.dart';
import '../../widgets/common/adaptive_layout.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/state_widgets.dart';
import '../../widgets/event/event_list_skeleton.dart';

String? _adminUid(BuildContext context) {
  final s = context.read<AuthBloc>().state;
  return s is AuthAuthenticated ? s.user.uid : null;
}

Color _roleColor(String role) {
  switch (role) {
    case UserRole.admin:
      return AppColors.primary;
    case UserRole.organizer:
      return const Color(0xFFD97706);
    default:
      return AppColors.secondary;
  }
}

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

  Future<void> _addUser(BuildContext context) async {
    final bloc = context.read<UserManagementBloc>();
    final data = await showDialog<_NewUser>(
      context: context,
      builder: (_) => const _AddUserDialog(),
    );
    if (data == null) return;
    bloc.add(UserCreateRequested(
      fullName: data.name,
      email: data.email,
      password: data.password,
      role: data.role,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addUser(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tambah Pengguna'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: BlocBuilder<UserManagementBloc, UserManagementState>(
          buildWhen: (prev, curr) => !(prev is UserManagementLoaded &&
              (curr is UserManagementSuccess || curr is UserManagementError)),
          builder: (context, state) {
            if (state is UserManagementLoaded) return _Content(state: state);
            if (state is UserManagementError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context
                    .read<UserManagementBloc>()
                    .add(const UsersFetchRequested()),
              );
            }
            return const EventListSkeleton();
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});
  final UserManagementLoaded state;

  static const _filters = <(UserFilter, String)>[
    (UserFilter.all, 'Semua'),
    (UserFilter.user, 'Mahasiswa'),
    (UserFilter.organizer, 'Penyelenggara'),
    (UserFilter.admin, 'Admin'),
    (UserFilter.disabled, 'Nonaktif'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final items = state.filtered;
    final selfUid = context.select<AuthBloc, String?>((bloc) {
      final s = bloc.state;
      return s is AuthAuthenticated ? s.user.uid : null;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kelola Pengguna',
                  style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text('Tambah akun, ubah peran, dan nonaktifkan pengguna',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => context
                    .read<UserManagementBloc>()
                    .add(UsersSearchChanged(v)),
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau email',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (final f in _filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${f.$2} (${state.count(f.$1)})'),
                    selected: state.filter == f.$1,
                    showCheckmark: false,
                    onSelected: (_) => context
                        .read<UserManagementBloc>()
                        .add(UsersFilterChanged(f.$1)),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: state.filter == f.$1
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (state.busy)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(minHeight: 3),
          ),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(
                  title: 'Pengguna Tidak Ditemukan',
                  message: 'Coba kata kunci atau filter lain.',
                  icon: Icons.people_outline_rounded,
                )
              : AdaptiveCardList<UserModel>(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  spacing: 10,
                  minItemWidth: 380,
                  items: items,
                  itemBuilder: (context, u) =>
                      _UserCard(user: u, isSelf: u.uid == selfUid),
                ),
        ),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.isSelf});
  final UserModel user;
  final bool isSelf;

  Future<void> _changeRole(BuildContext context) async {
    final bloc = context.read<UserManagementBloc>();
    final actor = _adminUid(context);
    if (actor == null) return;
    final role = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ubah Peran'),
        children: [
          for (final r in const [
            (UserRole.user, 'Mahasiswa', Icons.school_outlined),
            (UserRole.organizer, 'Penyelenggara', Icons.groups_outlined),
            (UserRole.admin, 'Admin', Icons.admin_panel_settings_outlined),
          ])
            ListTile(
              leading: Icon(r.$3, color: _roleColor(r.$1)),
              title: Text(r.$2),
              trailing: user.role == r.$1
                  ? const Icon(Icons.check_rounded, color: AppColors.success)
                  : null,
              onTap: () => Navigator.of(ctx).pop(r.$1),
            ),
        ],
      ),
    );
    if (role == null || role == user.role) return;
    bloc.add(UserRoleChangeRequested(actorUid: actor, uid: user.uid, role: role));
  }

  Future<void> _toggle(BuildContext context) async {
    final bloc = context.read<UserManagementBloc>();
    final actor = _adminUid(context);
    if (actor == null) return;
    final disable = !user.disabled;
    final ok = await showConfirmDialog(
      context,
      title: disable ? 'Nonaktifkan akun?' : 'Aktifkan kembali akun?',
      message: disable
          ? '${user.fullName} tidak akan bisa login lagi. Akun tetap ada di '
              'Firebase Authentication; penghapusan permanen dilakukan lewat '
              'Firebase Console.'
          : '${user.fullName} dapat login kembali.',
      confirmLabel: disable ? 'Ya, Nonaktifkan' : 'Ya, Aktifkan',
      destructive: disable,
    );
    if (ok != true) return;
    bloc.add(UserDisabledToggled(actorUid: actor, user: user, disabled: disable));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final photo = user.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;
    final initial = user.fullName.isNotEmpty
        ? user.fullName.characters.first.toUpperCase()
        : '?';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: _roleColor(user.role).withValues(alpha: 0.12),
              backgroundImage: hasPhoto
                  ? NetworkImage(CloudinaryUrl.avatar(photo, size: 96))
                  : null,
              child: hasPhoto
                  ? null
                  : Text(initial,
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _roleColor(user.role))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName.isEmpty ? '(tanpa nama)' : user.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  Text(user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(
                          color: AppColors.textSecondary, fontSize: 11.5)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _Badge(user.roleLabel, _roleColor(user.role)),
                      if (user.disabled) const _Badge('Nonaktif', AppColors.error),
                      if (isSelf) const _Badge('Anda', AppColors.textSecondary),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Aksi',
              enabled: !isSelf,
              onSelected: (v) => v == 'role' ? _changeRole(context) : _toggle(context),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'role',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.swap_horiz_rounded),
                    title: Text('Ubah peran'),
                  ),
                ),
                PopupMenuItem(
                  value: 'toggle',
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      user.disabled
                          ? Icons.lock_open_rounded
                          : Icons.block_rounded,
                      color: user.disabled ? AppColors.success : AppColors.error,
                    ),
                    title: Text(user.disabled ? 'Aktifkan' : 'Nonaktifkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color, fontWeight: FontWeight.w800)),
    );
  }
}

class _NewUser {
  const _NewUser(this.name, this.email, this.password, this.role);
  final String name;
  final String email;
  final String password;
  final String role;
}

class _AddUserDialog extends StatefulWidget {
  const _AddUserDialog();

  @override
  State<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<_AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = UserRole.user;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context)
        .pop(_NewUser(_name.text.trim(), _email.text.trim(), _password.text, _role));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Pengguna'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: Validators.fullName,
                  decoration: const InputDecoration(
                    labelText: 'Nama lengkap / nama organisasi',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _password,
                  label: 'Password awal (min. 8 karakter)',
                  validator: Validators.password,
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  isExpanded: true,
                  onChanged: (v) => setState(() => _role = v ?? UserRole.user),
                  decoration: const InputDecoration(
                    labelText: 'Peran',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: UserRole.user, child: Text('Mahasiswa')),
                    DropdownMenuItem(
                        value: UserRole.organizer,
                        child: Text('Penyelenggara')),
                    DropdownMenuItem(
                        value: UserRole.admin, child: Text('Admin')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
          child: const Text('Buat Akun'),
        ),
      ],
    );
  }
}
