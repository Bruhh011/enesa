import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/profile/profile_bloc.dart';
import '../../bloc/profile/profile_event.dart';
import '../../core/utils/validators.dart';
import '../auth/password_field.dart';

/// Membuka dialog ubah password lalu mengirim ProfilePasswordChangeRequested.
Future<void> promptChangePassword(BuildContext context) async {
  final bloc = context.read<ProfileBloc>();
  final result = await showDialog<({String current, String next})>(
    context: context,
    builder: (_) => const _ChangePasswordDialog(),
  );
  if (result != null) {
    bloc.add(ProfilePasswordChangeRequested(
      currentPassword: result.current,
      newPassword: result.next,
    ));
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((current: _current.text, next: _next.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Password'),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PasswordField(
                  controller: _current,
                  label: 'Password saat ini',
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Password saat ini wajib diisi'
                      : null,
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _next,
                  label: 'Password baru (min. 8 karakter)',
                  validator: (v) {
                    final base = Validators.password(v);
                    if (base != null) return base;
                    if (v == _current.text) {
                      return 'Password baru harus berbeda dari yang lama';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _confirm,
                  label: 'Konfirmasi password baru',
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                  validator: (v) => Validators.confirmPassword(v, _next.text),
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
          style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
