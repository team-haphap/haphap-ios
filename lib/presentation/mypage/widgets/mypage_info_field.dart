import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Android `MyPageInfoField.kt`에 대응.
class MyPageInfoField extends StatelessWidget {
  const MyPageInfoField({
    super.key,
    required this.labelText,
    required this.iconAsset,
    required this.contentText,
  });

  final String labelText;
  final String iconAsset;
  final String contentText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: AppTextStyles.bodySemiBold14.copyWith(
            color: AppColors.gray600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(iconAsset, width: 24, height: 24),
              const SizedBox(width: 4),
              Text(
                contentText,
                style: AppTextStyles.bodySemiBold16.copyWith(
                  color: AppColors.gray600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
