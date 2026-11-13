import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// 빈 상태 (Android `HomeEmptyComponent.kt`에 대응).
class HomeEmpty extends StatelessWidget {
  const HomeEmpty({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 60, bottom: 61),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.captionSemiBold12.copyWith(
            color: AppColors.gray400,
          ),
        ),
      ),
    );
  }
}
