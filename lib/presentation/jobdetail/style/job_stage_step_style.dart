import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../type/job_step_status.dart';

/// Android `JobStageStepStyle.kt`에 대응.
class JobStageStepStyle {
  const JobStageStepStyle({
    required this.circleColor,
    required this.numberColor,
    required this.stageNameStyle,
    required this.stateText,
    required this.stateSpacerHeight,
    required this.stateTextColor,
    required this.stateTextStyle,
  });

  final Color circleColor;
  final Color numberColor;
  final TextStyle stageNameStyle;
  final String stateText;
  final double stateSpacerHeight;
  final Color stateTextColor;
  final TextStyle stateTextStyle;
}

/// `isActive` = [JobStepStatus.upcoming]가 아닌 경우
/// (completed/inProgress 모두 "활성" 스타일로 취급).
JobStageStepStyle jobStageStepStyle(JobStepStatus status) {
  final isActive = status != JobStepStatus.upcoming;

  return JobStageStepStyle(
    circleColor: isActive ? AppColors.primary500 : AppColors.gray200,
    numberColor: isActive ? AppColors.gray100 : AppColors.gray500,
    stageNameStyle: isActive
        ? AppTextStyles.captionSemiBold10
        : AppTextStyles.captionRegular10,
    stateText: switch (status) {
      JobStepStatus.completed => '완료',
      JobStepStatus.inProgress => '진행중',
      JobStepStatus.upcoming => '대기',
    },
    stateSpacerHeight: isActive ? 3 : 2,
    stateTextColor: isActive ? AppColors.primary100 : AppColors.gray300,
    stateTextStyle: isActive
        ? AppTextStyles.captionMedium10
        : AppTextStyles.captionRegular10,
  );
}
