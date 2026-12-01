import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../util/keep_words.dart';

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
    final style = AppTextStyles.captionMedium10;
    final radius = (style.fontSize! * (style.height ?? 1.2)) / 2 + 2;
    // 한 문단으로 그려서 길면 단어 단위로 자연스럽게 줄바꿈되고(말줄임 없음,
    // QA 시트 '긴 전형명 두 줄 처리'), D-day는 '발표' 뒤에 붙어 쪼개지지 않는다.
    // D-day는 한 덩어리로 유지한다("확인 중"도 쪼개지지 않게).
    final dDayText = keepWords(dDay).replaceAll(' ', '\u00A0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: keepWords(stage.isEmpty ? '발표' : '$stage 발표'),
              style: style.copyWith(color: AppColors.gray600),
            ),
            if (dDay.isNotEmpty)
              TextSpan(
                text: '\u00A0$dDayText',
                style: style.copyWith(color: AppColors.gray700),
              ),
          ],
        ),
      ),
    );
  }
}
