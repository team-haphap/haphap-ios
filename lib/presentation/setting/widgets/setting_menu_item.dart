import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// Android `SettingMenuItem.kt`에 대응.
class SettingMenuItem extends StatelessWidget {
  const SettingMenuItem({
    super.key,
    required this.text,
    this.textColor = AppColors.gray700,
    this.onClick,
  });

  final String text;
  final Color textColor;
  final VoidCallback? onClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onClick ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: SizedBox(
          width: double.infinity,
          child: Text(
            text,
            style: AppTextStyles.bodySemiBold14.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}
