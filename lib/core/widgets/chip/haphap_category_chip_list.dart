import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

import '../../../domain/entity/home/job_category.dart';
import 'haphap_filter_chip.dart';

/// 카테고리 필터칩 목록 (Android `HapHapCategoryChipList.kt`에 대응).
/// 홈/리스트 탭에서 공용으로 쓰인다.
class HapHapCategoryChipList extends StatelessWidget {
  const HapHapCategoryChipList({
    super.key,
    required this.selectedCategories,
    required this.onFilterClick,
    this.onIconFilterClick,
    this.filterBadgeCount = 0,
  });

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final ValueChanged<String> onFilterClick;
  final VoidCallback? onIconFilterClick;

  /// 필터 아이콘 위 숫자 배지(디자인 '필터_적용완료'). 0이면 숨긴다.
  final int filterBadgeCount;

  @override
  Widget build(BuildContext context) {
    // Android `LazyRow`처럼 높이는 칩 높이에 맞추고 칩은 위쪽 정렬한다.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              HapHapFilterChip(
                content: const FilterChipIconContent(
                  'assets/icons/common/icn_filter.svg',
                ),
                onFilterClick: onIconFilterClick ?? () {},
              ),
              if (filterBadgeCount > 0)
                Positioned(
                  left: 24,
                  top: -2,
                  child: IgnorePointer(
                    child: _FilterCountBadge(count: filterBadgeCount),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          HapHapFilterChip(
            content: const FilterChipTextContent(jobCategoryAllLabel),
            isFilterSelected: selectedCategories.isEmpty,
            onFilterClick: () => onFilterClick(jobCategoryAllLabel),
          ),
          for (final category in JobCategory.values) ...[
            const SizedBox(width: 8),
            HapHapFilterChip(
              content: FilterChipTextContent(category.label),
              isFilterSelected: selectedCategories.contains(category),
              onFilterClick: () => onFilterClick(category.label),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterCountBadge extends StatelessWidget {
  const _FilterCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.gray500,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$count',
        style: AppTextStyles.captionSemiBold10.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: AppColors.white,
        ),
      ),
    );
  }
}
