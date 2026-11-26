import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../bloc/profile/profile_state.dart';
import '../common/app_dialog.dart';

/// Menampilkan dialog proses (selama upload/ganti password) dan dialog hasil
/// (berhasil/gagal) untuk ProfileBloc. Dipasang sekali di atas halaman profil.
class ProfileFeedbackListener extends StatefulWidget {
  const ProfileFeedbackListener({super.key, required this.child});
  final Widget child;

  @override
  State<ProfileFeedbackListener> createState() =>
      _ProfileFeedbackListenerState();
}

class _ProfileFeedbackListenerState extends State<ProfileFeedbackListener> {
  bool _progressOpen = false;

  void _closeProgress() {
    if (!_progressOpen) return;
    _progressOpen = false;
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _showProgress(String message) {
    if (_progressOpen) return;
    _progressOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 18),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileBusy) {
          _showProgress(state.message);
          return;
        }
        _closeProgress();
        if (state is ProfilePhotoSuccess) {
          context.read<AuthBloc>().add(AuthPhotoUpdated(state.photoUrl));
          showSuccessDialog(
            context,
            title: 'Foto Profil Diperbarui',
            message: 'Foto profil Anda berhasil diganti.',
          );
        } else if (state is ProfilePasswordSuccess) {
          showSuccessDialog(
            context,
            title: 'Password Diubah',
            message: 'Password Anda berhasil diubah.',
          );
        } else if (state is ProfileFailure) {
          showErrorDialog(context, title: 'Gagal', message: state.message);
        }
      },
      child: widget.child,
    );
  }
}
