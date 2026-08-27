import 'package:flutter/material.dart';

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
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: stages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return HapHapFilterChip(
            content: FilterChipTextContent(stages[index].stageName),
            isFilterSelected: index == selectedStage,
            onFilterClick: () => onStageClick(index),
          );
        },
      ),
    );
  }
}
