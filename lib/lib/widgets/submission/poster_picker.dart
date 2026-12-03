import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../common/poster_image.dart';

/// Area pilih poster dengan pratinjau dan pesan error.
/// [bytes] = poster baru yang dipilih; [networkUrl] = poster yang sudah ada.
class PosterPicker extends StatelessWidget {
  const PosterPicker({
    super.key,
    required this.bytes,
    required this.onPick,
    this.networkUrl,
    this.error,
    this.enabled = true,
  });

  final Uint8List? bytes;
  final String? networkUrl;
  final VoidCallback onPick;
  final String? error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final hasNetwork = networkUrl != null && networkUrl!.isNotEmpty;
    final hasImage = bytes != null || hasNetwork;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onPick : null,
          child: Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: error != null ? AppColors.error : AppColors.border,
                width: error != null ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: !hasImage
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate_outlined,
                          size: 40, color: AppColors.secondary),
                      const SizedBox(height: 8),
                      Text('Pilih Poster Event',
                          style: t.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      Text('JPG, PNG, atau WebP • maks. 5 MB',
                          style: t.bodySmall
                              ?.copyWith(color: AppColors.textSecondary)),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      if (bytes != null)
                        Image.memory(bytes!, fit: BoxFit.cover)
                      else
                        PosterImage(url: networkUrl!, requestWidth: 900),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit_outlined,
                                  size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text('Ganti',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(error!,
                style: t.bodySmall?.copyWith(color: AppColors.error)),
          ),
      ],
    );
  }
}
