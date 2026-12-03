import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class StatusStyle {
  const StatusStyle(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;

  static StatusStyle of(String status) {
    switch (status) {
      case EventStatus.approved:
        return const StatusStyle(
            'Disetujui', AppColors.success, Icons.check_circle_outline);
      case EventStatus.rejected:
        return const StatusStyle(
            'Ditolak', AppColors.error, Icons.cancel_outlined);
      case EventStatus.ended:
        return const StatusStyle(
            'Berakhir', AppColors.textSecondary, Icons.event_busy_outlined);
      default:
        return const StatusStyle('Menunggu Tinjauan', Color(0xFFD97706),
            Icons.hourglass_top_rounded);
    }
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final s = StatusStyle.of(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: s.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(s.icon, size: 13, color: s.color),
          const SizedBox(width: 4),
          Text(s.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: s.color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
