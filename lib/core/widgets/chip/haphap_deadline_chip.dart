import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// 마감(디데이) 상태칩 — "{전형명} 발표" + dDay 형태로 표시된다.
/// 전형명 부분은 gray600, 디데이 부분은 gray700.
class HapHapDeadlineChip extends StatelessWidget {
  const HapHapDeadlineChip({
    super.key,
    required this.stage,
    required this.dDay,
  });

  final String stage;
  final String dDay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // QA 시트 '긴 전형명 두 줄 처리'(말줄임·잘림 없음) / Android와 같이
          // 폭이 모자라면 전형명 쪽이 줄바꿈되고 D-day는 쪼개지지 않게 둔다.
          Flexible(
            child: Text(
              stage.isEmpty ? '발표' : '$stage 발표',
              style: AppTextStyles.captionMedium10.copyWith(
                color: AppColors.gray600,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Text(
            dDay,
            style: AppTextStyles.captionMedium10.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ],
      ),
    );
  }
}
