import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// 섹션 타이틀 (Android `HomeCardTitle.kt`에 대응).
class HomeCardTitle extends StatelessWidget {
  const HomeCardTitle({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTextStyles.subtitleBold20.copyWith(
                color: AppColors.gray800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              style: AppTextStyles.captionMedium12.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
