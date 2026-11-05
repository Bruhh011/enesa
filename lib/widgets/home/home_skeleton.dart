import 'package:flutter/material.dart';

import '../common/skeleton_box.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 160, height: 22),
                  SizedBox(height: 8),
                  SkeletonBox(width: 220, height: 14),
                ],
              ),
            ),
            SkeletonBox(width: 40, height: 40, radius: 20),
          ],
        ),
        const SizedBox(height: 20),
        const SkeletonBox(height: 50, radius: 14),
        const SizedBox(height: 20),
        const SkeletonBox(height: 214, radius: 24),
        const SizedBox(height: 24),
        const SkeletonBox(width: 150, height: 18),
        const SizedBox(height: 12),
        const Row(
          children: [
            SkeletonBox(width: 100, height: 40, radius: 20),
            SizedBox(width: 10),
            SkeletonBox(width: 110, height: 40, radius: 20),
            SizedBox(width: 10),
            SkeletonBox(width: 100, height: 40, radius: 20),
          ],
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < 3; i++) ...const [
          SkeletonBox(height: 140, radius: 20),
          SizedBox(height: 12),
        ],
      ],
    );
  }
}
