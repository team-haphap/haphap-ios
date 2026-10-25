import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// iOS 디자인(Figma `log-in/apple_btn`)의 "애플로 시작하기" 버튼.
/// Android에는 없는 iOS 전용 버튼이다.
class AppleLoginButton extends StatelessWidget {
  const AppleLoginButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.gray700,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.apple, size: 20, color: AppColors.white),
            const SizedBox(width: 14),
            Text(
              '애플로 시작하기',
              style: AppTextStyles.captionSemiBold12.copyWith(
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
