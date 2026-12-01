import '../../../core/util/keep_words.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/status_chip_type.dart';
import '../../../core/widgets/chip/haphap_status_chip.dart';
import '../type/job_step_report_type.dart';

/// Android `JobStepReportItem.kt`에 대응.
class JobStepReportItem extends StatelessWidget {
  const JobStepReportItem({
    super.key,
    required this.time,
    required this.nickName,
    required this.result,
    required this.stage,
  });

  final String time;
  final String nickName;
  final JobStepReportType result;
  final String stage;

  @override
  Widget build(BuildContext context) {
    // 디자인 QA — 라이팅 통일: 결과 문장은 모두 느낌표 없이 끝낸다.
    final content = switch (result) {
      JobStepReportType.pass => '$nickName이(가) 합격 결과를 공유했어요',
      JobStepReportType.fail => '$nickName이(가) 불합격 결과를 공유했어요',
      JobStepReportType.pending => '$nickName이(가) 대기 상태를 공유했어요',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    time,
                    style: AppTextStyles.captionRegular11.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '새 제보 등록!',
                          style: AppTextStyles.bodySemiBold14.copyWith(
                            color: AppColors.gray800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          // 단어 중간에서 줄이 바뀌지 않게 한다('공 / 유했어요' 방지).
                          keepWords(content),
                          style: AppTextStyles.captionRegular11.copyWith(
                            color: AppColors.gray600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // 디자인 QA — 전형명이 길어도 '익명의 오리가~' 문장이 좁아지지
                  // 않도록 칩 폭을 줄 폭의 110/320(디자인 최대 칩 비율)으로
                  // 제한하고, 넘치면 말줄임 없이 칩 안에서 줄바꿈한다.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 110 / 320,
                    ),
                    child: HapHapStatusChip(
                      text: stage,
                      type: StatusChipType.stage,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.gray100),
        ],
      ),
    );
  }
}
