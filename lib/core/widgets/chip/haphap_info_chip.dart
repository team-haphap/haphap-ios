import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../type/info_chip_type.dart';

/// 정보칩 공용 컴포넌트 (Android `HapHapInfoChip.kt`에 대응).
///
/// @param chipText 칩에 표시할 텍스트
/// @param type 칩 타입
class HapHapInfoChip extends StatelessWidget {
  const HapHapInfoChip({super.key, required this.chipText, required this.type});

  final String chipText;
  final InfoChipType type;

  @override
  Widget build(BuildContext context) {
    final (textColor, backgroundColor) = switch (type) {
      InfoChipType.expected => (AppColors.primary100, AppColors.sub100),
      InfoChipType.count => (AppColors.gray500, AppColors.gray100),
      InfoChipType.closed => (AppColors.gray400, AppColors.gray100),
      InfoChipType.closedDarkness => (AppColors.white, AppColors.gray500),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        chipText,
        style: AppTextStyles.captionSemiBold12.copyWith(color: textColor),
      ),
    );
  }
}
