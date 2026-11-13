import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// 커뮤니티 기능 출시 전 탭 안내 화면.
class CommunityComingSoonPage extends StatelessWidget {
  const CommunityComingSoonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: Center(
        child: Text(
          '커뮤니티를 준비하고 있어요',
          style: AppTextStyles.bodySemiBold18.copyWith(
            color: AppColors.gray500,
          ),
        ),
      ),
    );
  }
}
