import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/model/detail/job_step_model.dart';
import '../style/job_stage_step_style.dart';

/// Android `JobStageStepRow.kt`에 대응.
class JobStageStepRow extends StatelessWidget {
  const JobStageStepRow({super.key, required this.steps});

  final List<JobStepModel> steps;

  @override
  Widget build(BuildContext context) {
    // Android `LazyRow`처럼 높이는 내용에 맞춘다.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, step) in steps.indexed) ...[
            if (index > 0) const SizedBox(width: 2),
            _JobStageStep(step: step),
          ],
        ],
      ),
    );
  }
}

class _JobStageStep extends StatelessWidget {
  const _JobStageStep({required this.step});

  final JobStepModel step;

  @override
  Widget build(BuildContext context) {
    final style = jobStageStepStyle(step.status);

    return Container(
      constraints: const BoxConstraints(minWidth: 46),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 23,
            height: 23,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: style.circleColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${step.number}',
              style: AppTextStyles.captionSemiBold12.copyWith(
                color: style.numberColor,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            step.stageName,
            style: style.stageNameStyle.copyWith(color: AppColors.gray800),
          ),
          SizedBox(height: style.stateSpacerHeight),
          Text(
            style.stateText,
            style: style.stateTextStyle.copyWith(color: style.stateTextColor),
          ),
        ],
      ),
    );
  }
}
