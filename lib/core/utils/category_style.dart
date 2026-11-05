import 'package:flutter/material.dart';

class CategoryStyle {
  CategoryStyle._();

  static const _palette = <Color>[
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFEA580C),
    Color(0xFFD97706),
    Color(0xFF0891B2),
    Color(0xFF16A34A),
    Color(0xFFDB2777),
    Color(0xFF0D9488),
  ];

  static Color color(String categoryId) {
    final sum = categoryId.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palette[sum % _palette.length];
  }

  static IconData icon(String name) {
    switch (name) {
      case 'school':
        return Icons.school_outlined;
      case 'mic':
        return Icons.mic_none_rounded;
      case 'build':
        return Icons.handyman_outlined;
      case 'emoji_events':
        return Icons.emoji_events_outlined;
      case 'videocam':
        return Icons.videocam_outlined;
      case 'groups':
        return Icons.groups_outlined;
      case 'work':
        return Icons.work_outline_rounded;
      case 'volunteer_activism':
        return Icons.volunteer_activism_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}
