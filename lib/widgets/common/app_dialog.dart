import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Dialog umum di tengah layar untuk memberi tahu hasil sebuah tindakan.
/// Menggantikan SnackBar agar pesan tidak terlewat.

Future<void> showSuccessDialog(
  BuildContext context, {
  String title = 'Berhasil',
  required String message,
}) {
  return _showResult(
    context,
    icon: Icons.check_circle_rounded,
    color: AppColors.success,
    title: title,
    message: message,
  );
}

Future<void> showErrorDialog(
  BuildContext context, {
  String title = 'Terjadi Kesalahan',
  required String message,
}) {
  return _showResult(
    context,
    icon: Icons.error_rounded,
    color: AppColors.error,
    title: title,
    message: message,
  );
}

/// Dialog konfirmasi. Mengembalikan true bila pengguna memilih konfirmasi.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  bool destructive = false,
}) {
  final color = destructive ? AppColors.error : AppColors.primary;
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: _IconBadge(
        icon: destructive
            ? Icons.warning_amber_rounded
            : Icons.help_outline_rounded,
        color: color,
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: color,
            minimumSize: const Size(110, 44),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

Future<void> _showResult(
  BuildContext context, {
  required IconData icon,
  required Color color,
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: _IconBadge(icon: icon, color: color),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}
