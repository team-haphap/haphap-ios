import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// 섹션 타이틀 (Android `HomeCardTitle.kt`에 대응).
class HomeCardTitle extends StatelessWidget {
  const HomeCardTitle({
    super.key,
    required this.title,
    required this.description,
    required this.isMore,
    this.onMoreClick,
  });

  final String title;
  final String description;
  final bool isMore;
  final VoidCallback? onMoreClick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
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
          if (isMore)
            NoRippleClickable(
              onTap: onMoreClick ?? () {},
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '더보기',
                  style: AppTextStyles.captionMedium12.copyWith(
                    color: AppColors.gray300,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
