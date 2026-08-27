import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Android `JobDetailReportEmptyComponent.kt`에 대응.
class JobDetailReportEmpty extends StatelessWidget {
  const JobDetailReportEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              '오늘은 아직 공유된 결과가 없어요',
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
