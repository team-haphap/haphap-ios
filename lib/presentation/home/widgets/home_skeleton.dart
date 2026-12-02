import 'package:flutter/material.dart';

import '../../../core/widgets/skeleton/haphap_content_skeletons.dart';
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 64),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: AspectRatio(
            aspectRatio: 320 / 198,
            child: HapHapSkeletonBox(radius: 12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            for (var index = 0; index < 5; index++)
              const HapHapSkeletonBox(
                width: 8,
                height: 8,
                shape: BoxShape.circle,
              ),
          ],
        ),
        const SizedBox(height: 34),
        const _SectionHeading(titleWidth: 135, subtitleWidth: 154),
        const SizedBox(height: 17),
        const _PostingRow(),
        const SizedBox(height: 45),
        const _SectionHeading(titleWidth: 244, subtitleWidth: 199),
        const SizedBox(height: 17),
        const HapHapSkeletonChips(widths: [36, 41, 41, 53, 41, 41, 41]),
        const SizedBox(height: 16),
        const _PostingRow(),
        const SizedBox(height: 26),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: AspectRatio(
            aspectRatio: 320 / 107,
            child: HapHapSkeletonBox(radius: 8),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.titleWidth,
    required this.subtitleWidth,
  });

  final double titleWidth;
  final double subtitleWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HapHapSkeletonBox(width: titleWidth, height: 17),
          const SizedBox(height: 11),
          HapHapSkeletonBox(width: subtitleWidth, height: 10),
        ],
      ),
    );
  }
}

class _PostingRow extends StatelessWidget {
  const _PostingRow();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        spacing: 5,
        children: [
          for (var index = 0; index < 3; index++)
            const SizedBox(
              width: 155.5,
              child: HapHapPostingCardSkeleton(horizontal: true),
            ),
        ],
      ),
    );
  }
}
