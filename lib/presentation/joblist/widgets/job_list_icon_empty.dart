import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// 빈 상태 (Android `IconEmptyComponent.kt`에 대응).
class JobListIconEmpty extends StatelessWidget {
  const JobListIconEmpty({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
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
            textAlign: TextAlign.center,
            style: AppTextStyles.captionSemiBold12.copyWith(
              color: AppColors.gray400,
            ),
          ),
        ],
      ),
    );
  }
}
