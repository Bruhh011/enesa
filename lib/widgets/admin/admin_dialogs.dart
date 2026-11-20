import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

Future<bool?> confirmApprove(BuildContext context, String title) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Setujui acara ini?'),
      content: Text(
          '"$title" akan dipublikasikan dan langsung tampil di aplikasi mahasiswa.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal')),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: FilledButton.styleFrom(minimumSize: const Size(110, 40)),
          child: const Text('Ya, Setujui'),
        ),
      ],
    ),
  );
}

/// Mengembalikan alasan penolakan, atau null bila dibatalkan.
Future<String?> askRejectReason(BuildContext context, String title) {
  return showDialog<String>(
    context: context,
    builder: (_) => RejectDialog(eventTitle: title),
  );
}

class RejectDialog extends StatefulWidget {
  const RejectDialog({super.key, required this.eventTitle});
  final String eventTitle;

  @override
  State<RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<RejectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_reason.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak pengajuan'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('"${widget.eventTitle}"',
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reason,
              autofocus: true,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Alasan minimal 5 karakter'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Alasan penolakan',
                hintText: 'Mis. berkas izin belum dilampirkan',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal')),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            minimumSize: const Size(100, 40),
          ),
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}

Future<bool?> confirmDelete(BuildContext context, String title) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.warning_amber_rounded,
            color: AppColors.error, size: 28),
      ),
      title: const Text('Hapus Acara Ini?'),
      content: Text(
        'Apakah Anda yakin ingin menghapus "$title"? Tindakan ini akan '
        'menghapus acara dari sistem dan tidak dapat diakses lagi oleh '
        'mahasiswa di aplikasi.',
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal')),
        FilledButton.icon(
          onPressed: () => Navigator.of(ctx).pop(true),
          icon: const Icon(Icons.delete_outline_rounded, size: 18),
          label: const Text('Ya, Hapus Acara'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            minimumSize: const Size(0, 40),
          ),
        ),
      ],
    ),
  );
}
