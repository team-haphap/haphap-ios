import 'package:flutter/material.dart';

import 'haphap_skeleton_box.dart';

class HapHapSkeletonChips extends StatelessWidget {
  const HapHapSkeletonChips({super.key, required this.widths});

  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          spacing: 8,
          children: [
            for (final width in widths)
              HapHapSkeletonBox(width: width, height: 36, radius: 100),
          ],
        ),
      ),
    );
  }
}

class HapHapPostingCardSkeleton extends StatelessWidget {
  const HapHapPostingCardSkeleton({super.key, this.horizontal = false});

  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: horizontal
              ? BorderRadius.circular(4)
              : const BorderRadius.vertical(top: Radius.circular(8)),
          child: const HapHapSkeletonBox(height: 74, radius: 0),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal ? 0 : 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: horizontal ? 6 : 8),
              HapHapSkeletonBox(
                width: horizontal ? 123 : 67,
                height: 17,
                radius: 100,
              ),
              SizedBox(height: horizontal ? 6 : 8),
              Padding(
                padding: EdgeInsets.only(left: horizontal ? 4 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HapHapSkeletonBox(
                      width: horizontal ? 37 : 36,
                      height: horizontal ? 12 : 13,
                      radius: horizontal ? 4 : 100,
                    ),
                    SizedBox(height: horizontal ? 10 : 9),
                    HapHapSkeletonBox(
                      width: horizontal ? 124 : 123,
                      height: horizontal ? 10 : 11,
                      radius: horizontal ? 4 : 100,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
