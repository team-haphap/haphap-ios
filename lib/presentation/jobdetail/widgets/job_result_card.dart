import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../type/job_result_card_type.dart';

/// Android `JobResultCard.kt`에 대응.
class JobResultCard extends StatelessWidget {
  const JobResultCard({super.key, required this.type, required this.count});

  final JobResultCardType type;

  /// null이면 아직 불러오지 못한 상태 — '-'로 보여준다.
  final int? count;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            type.imageAsset,
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            color: AppColors.white,
            // Android `Modifier.border`처럼 테두리는 위에 그려지고 자리를 차지하지 않는다.
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: AppColors.gray100, width: 1),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  count == null ? '-' : '$count',
                  style: AppTextStyles.bodyBold18.copyWith(
                    color: AppColors.gray700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  type.label,
                  style: AppTextStyles.captionBold12.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
