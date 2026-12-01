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
    this.singleLine = false,
  });

  final String stage;
  final String dDay;

  /// 홈 카드(디자인 '모든 이 카드 글자수 고정') — 한 줄로 고정하고 전형명이
  /// 길면 전형명 쪽만 말줄임한다. D-day("확인 중" 등)는 항상 보인다.
  /// '발표'는 붙이지 않는다(디자인 기준).
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.captionMedium10;
    if (singleLine) return _buildSingleLine(style);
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

  Widget _buildSingleLine(TextStyle style) {
    // 전형 없이 라벨만 있으면(예: 마감) 라벨만 보여준다.
    if (stage.isEmpty && dDay.isNotEmpty) {
      return _pill(
        Text(
          dDay,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: style.copyWith(color: AppColors.gray700),
        ),
      );
    }
    // 홈 카드는 디자인대로 '발표' 없이 "{전형명} {D-day}"(예: 2차 면접 확인 중).
    final stageText = stage;
    return LayoutBuilder(
      builder: (context, constraints) => _pill(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                dDay.isEmpty ? stageText : '$stageText ',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: style.copyWith(color: AppColors.gray600),
              ),
            ),
            if (dDay.isNotEmpty) ...[
              const SizedBox(width: 2),
              // 라벨은 우선 보여주되, 비정상적으로 길어도 칩 밖으로 넘치지 않게.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth.isFinite
                      ? (constraints.maxWidth - 14) * 0.7
                      : double.infinity,
                ),
                child: Text(
                  dDay,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: style.copyWith(color: AppColors.gray700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pill(Widget child) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.gray100,
      borderRadius: BorderRadius.circular(100),
    ),
    child: child,
  );
}
