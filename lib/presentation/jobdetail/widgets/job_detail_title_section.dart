import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Android `JobDetailTitleSection.kt`에 대응.
class JobDetailTitleSection extends StatelessWidget {
  const JobDetailTitleSection({
    super.key,
    required this.companyName,
    required this.jobTitle,
    required this.keywords,
    required this.statusText,
  });

  final String companyName;
  final String jobTitle;
  final List<String> keywords;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            companyName,
            style: AppTextStyles.bodyBold14.copyWith(color: AppColors.gray800),
          ),
          const SizedBox(height: 8),
          Text(
            jobTitle,
            style: AppTextStyles.subtitleBold24.copyWith(
              color: AppColors.gray800,
            ),
          ),
          if (keywords.isNotEmpty || statusText.trim().isNotEmpty)
            const SizedBox(height: 8),
          // 정보가 많거나 길면 다음 줄로 넘긴다(넘침 방지).
          if (keywords.isNotEmpty || statusText.trim().isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final keyword in keywords)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      keyword,
                      style: AppTextStyles.bodySemiBold13.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                  ),
                // 진행 예정 / [전형명] 진행 중 / 마감 — 파란 박스로 강조.
                if (statusText.trim().isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary500,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      statusText,
                      style: AppTextStyles.captionSemiBold12.copyWith(
                        color: AppColors.gray100,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
