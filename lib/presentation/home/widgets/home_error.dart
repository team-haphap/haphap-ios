import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// 네트워크 오류 상태 (Android `HomeErrorComponent.kt`에 대응).
class HomeError extends StatelessWidget {
  const HomeError({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 90),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            SvgPicture.asset(
              'assets/icons/common/icn_alert.svg',
              width: 53,
              height: 53,
              colorFilter: const ColorFilter.mode(
                AppColors.gray200,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              text,
              style: AppTextStyles.captionSemiBold12.copyWith(
                color: AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
