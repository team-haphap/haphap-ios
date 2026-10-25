import 'package:flutter/material.dart';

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
  });

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final ValueChanged<String> onFilterClick;
  final VoidCallback? onIconFilterClick;

  @override
  Widget build(BuildContext context) {
    // Android `LazyRow`처럼 높이는 칩 높이에 맞추고 칩은 위쪽 정렬한다.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HapHapFilterChip(
            content: const FilterChipIconContent(
              'assets/icons/common/icn_filter.svg',
            ),
            onFilterClick: onIconFilterClick ?? () {},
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
