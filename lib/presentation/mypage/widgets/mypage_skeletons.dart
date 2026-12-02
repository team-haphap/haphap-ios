import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';

/// Android `MyPageProfileSkeleton.kt` 등 마이페이지 스켈레톤에 대응.
class MyPageProfileSkeleton extends StatelessWidget {
  const MyPageProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HapHapSkeletonBox(width: 50, height: 50, shape: BoxShape.circle),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 6),
              HapHapSkeletonBox(width: 140, height: 19),
              SizedBox(height: 12),
              HapHapSkeletonBox(width: 100, height: 10),
            ],
          ),
          Spacer(),
          HapHapSkeletonBox(width: 65, height: 24, radius: 100),
        ],
      ),
    );
  }
}

class MyPageAnnouncementSkeleton extends StatelessWidget {
  const MyPageAnnouncementSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: HapHapSkeletonBox(height: 36, radius: 6),
    );
  }
}

class MyPagePassCertificationSkeleton extends StatelessWidget {
  const MyPagePassCertificationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: HapHapSkeletonBox(height: 132, radius: 8)),
          SizedBox(width: 8),
          Expanded(child: HapHapSkeletonBox(height: 132, radius: 8)),
        ],
      ),
    );
  }
}

class MyPageApplicationSectionSkeleton extends StatelessWidget {
  const MyPageApplicationSectionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                HapHapSkeletonBox(width: 74, height: 12),
                Spacer(),
                HapHapSkeletonBox(width: 42, height: 10),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: const [
                _ApplicationCardSkeleton(),
                SizedBox(width: 12),
                _ApplicationCardSkeleton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationCardSkeleton extends StatelessWidget {
  const _ApplicationCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 289,
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.gray100),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HapHapSkeletonBox(width: 163, height: 12),
                SizedBox(height: 8),
                Row(
                  children: [
                    HapHapSkeletonBox(width: 57, height: 17),
                    SizedBox(width: 6),
                    HapHapSkeletonBox(width: 75, height: 17),
                  ],
                ),
                SizedBox(height: 11),
                HapHapSkeletonBox(width: 73, height: 9),
              ],
            ),
          ),
          HapHapSkeletonBox(width: 64, height: 64, radius: 8),
        ],
      ),
    );
  }
}
