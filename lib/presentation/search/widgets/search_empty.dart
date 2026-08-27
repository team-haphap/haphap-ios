import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/status_chip_type.dart';
import '../../../core/widgets/chip/haphap_status_chip.dart';

/// 빈 상태 (Android `search/component/EmptyComponent.kt`에 대응).
class SearchEmpty extends StatelessWidget {
  const SearchEmpty({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 47),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              text,
              style: AppTextStyles.captionSemiBold12.copyWith(
                color: AppColors.gray400,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '하단의',
                  style: AppTextStyles.captionSemiBold12.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
                const SizedBox(width: 2),
                const HapHapStatusChip(
                  text: '등록',
                  type: StatusChipType.category,
                ),
                const SizedBox(width: 2),
                Text(
                  '탭에서 내 결과를 공유할 수 있어요!',
                  style: AppTextStyles.captionSemiBold12.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
