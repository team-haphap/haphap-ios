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
      padding: const EdgeInsets.symmetric(horizontal: 13),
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

    // Android #136 — 칸 폭 60 고정, 번호 → 상태 → 전형명(2줄, 말줄임) 순서.
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 지름 23 원(디자인). 큰 글자 설정에서는 글자와 같은 비율로 커진다.
          // (alignment를 준 Container는 칸 폭 60까지 늘어나 타원이 되므로
          // 크기를 직접 정한다.)
          Container(
            width: _circleSize(context),
            height: _circleSize(context),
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
            style.stateText,
            style: style.stateTextStyle.copyWith(color: style.stateTextColor),
          ),
          const SizedBox(height: 4),
          Text(
            step.stageName,
            style: style.stageNameStyle.copyWith(color: AppColors.gray800),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

const _circleDiameter = 23.0;

double _circleSize(BuildContext context) => MediaQuery.textScalerOf(
  context,
).scale(_circleDiameter).clamp(_circleDiameter, _circleDiameter * 2);
