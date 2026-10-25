import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Android `SettingSectionTitle.kt`에 대응.
class SettingSectionTitle extends StatelessWidget {
  const SettingSectionTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.captionMedium12.copyWith(color: AppColors.gray400),
    );
  }
}
