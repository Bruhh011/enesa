import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.event_available_rounded,
                  color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.appName,
                    style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
                Text('Universitas Negeri Surabaya',
                    style: t.labelSmall
                        ?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(title,
            style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(subtitle,
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
