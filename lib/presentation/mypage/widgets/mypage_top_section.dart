import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Android `MyPageTopSection.kt`에 대응.
class MyPageTopSection extends StatelessWidget {
  const MyPageTopSection({super.key, required this.nameText});

  final String nameText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$nameText님의 마이페이지',
            style: AppTextStyles.subtitleBold22.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$nameText님의 합격 여정을 합합이 응원할게요',
            style: AppTextStyles.bodyMedium14.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }
}
