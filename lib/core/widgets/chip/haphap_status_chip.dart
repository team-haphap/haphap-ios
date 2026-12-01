import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../type/status_chip_type.dart';
import '../../util/keep_words.dart';

/// 상태칩 공용 컴포넌트 — 배경 sub100, 텍스트 primary500 고정.
/// 타입에 따라 텍스트 스타일만 바뀐다.
class HapHapStatusChip extends StatelessWidget {
  const HapHapStatusChip({
    super.key,
    required this.text,
    required this.type,
    this.singleLine = false,
  });

  final String text;
  final StatusChipType type;

  /// 한 줄로 고정하고 길면 말줄임한다(홈 카드 이미지 위 카테고리 칩).
  final bool singleLine;

  TextStyle get _textStyle => switch (type) {
    StatusChipType.category => AppTextStyles.captionSemiBold10,
    StatusChipType.stage => AppTextStyles.captionMedium12,
    StatusChipType.count => AppTextStyles.bodySemiBold14,
  };

  @override
  Widget build(BuildContext context) {
    final style = _textStyle;
    // 한 줄이면 알약(pill) 모양, 줄바꿈되면 같은 곡률의 둥근 사각형이 되도록
    // 한 줄 높이의 절반을 반지름으로 쓴다.
    final radius = singleLine
        ? 100.0
        : (style.fontSize! * (style.height ?? 1.2)) / 2 + 2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.sub100,
        borderRadius: BorderRadius.circular(radius),
      ),
      // 폭이 제한되면(예: 새 제보 목록) 말줄임 없이 칩 안에서 줄바꿈된다.
      child: singleLine
          ? Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: _textStyle.copyWith(color: AppColors.primary500),
            )
          : Text(
              keepWords(text),
              style: _textStyle.copyWith(color: AppColors.primary500),
            ),
    );
  }
}
