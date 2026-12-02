import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';

class SearchFieldSkeleton extends StatelessWidget {
  const SearchFieldSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.only(left: 20, right: 12),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const ColoredBox(
            color: AppColors.gray400,
            child: SizedBox(width: 1, height: 10),
          ),
          const Spacer(),
          SvgPicture.asset('assets/icons/common/icn_search_skeleton_clear.svg'),
        ],
      ),
    );
  }
}

class SearchSkeleton extends StatelessWidget {
  const SearchSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: HapHapSkeletonBox(width: 60, height: 10),
        ),
        const SizedBox(height: 13),
        for (var row = 0; row < 3; row++)
          SizedBox(
            height: 48,
            child: Row(
              children: [
                const HapHapSkeletonBox(width: 119, height: 12),
                const Spacer(),
                const HapHapSkeletonBox(width: 30, height: 10),
                SvgPicture.asset(
                  'assets/icons/common/icn_search_skeleton_delete.svg',
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        const Align(
          alignment: Alignment.centerLeft,
          child: HapHapSkeletonBox(width: 98, height: 10),
        ),
        const SizedBox(height: 11),
        for (var rank = 0; rank < 10; rank++)
          const SizedBox(
            height: 36,
            child: Row(
              children: [
                SizedBox(width: 4),
                HapHapSkeletonBox(width: 16, height: 12),
                SizedBox(width: 10),
                HapHapSkeletonBox(width: 119, height: 12),
              ],
            ),
          ),
      ],
    );
  }
}
