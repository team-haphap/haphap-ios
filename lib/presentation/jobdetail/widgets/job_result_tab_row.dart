import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/chip/haphap_filter_chip.dart';
import '../../../data/model/detail/job_result_tab_model.dart';

/// Android `JobResultTabRow.kt`에 대응.
class JobResultTabRow extends StatelessWidget {
  const JobResultTabRow({
    super.key,
    required this.stages,
    required this.selectedStage,
    required this.onStageClick,
  });

  final List<JobResultTabModel> stages;
  final int selectedStage;
  final ValueChanged<int> onStageClick;

  @override
  Widget build(BuildContext context) {
    // Android `LazyRow`처럼 높이는 내용에 맞춘다.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var index = 0; index < stages.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            HapHapFilterChip(
              content: FilterChipTextContent(stages[index].stageName),
              isFilterSelected: index == selectedStage,
              onFilterClick: () => onStageClick(index),
              // 디자인: 선택된 전형 칩은 파란색.
              selectedColor: AppColors.primary100,
            ),
          ],
        ],
      ),
    );
  }
}
