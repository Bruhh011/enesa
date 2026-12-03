import 'package:flutter/material.dart';

import '../common/skeleton_box.dart';

class EventListSkeleton extends StatelessWidget {
  const EventListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: const [
        SkeletonBox(height: 140, radius: 20),
        SizedBox(height: 12),
        SkeletonBox(height: 140, radius: 20),
        SizedBox(height: 12),
        SkeletonBox(height: 140, radius: 20),
        SizedBox(height: 12),
        SkeletonBox(height: 140, radius: 20),
      ],
    );
  }
}
