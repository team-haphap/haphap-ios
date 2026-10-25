import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../type/pass_result_status_button.dart';

/// Android `RegisterResultButton.kt`에 대응.
class RegisterResultButton extends StatelessWidget {
  const RegisterResultButton({
    super.key,
    required this.status,
    required this.isSelected,
    required this.onClick,
  });

  final PassResultStatusButton status;
  final bool isSelected;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? AppColors.sub300 : AppColors.gray100;
    final backgroundColor = isSelected ? AppColors.sub100 : AppColors.white;

    return NoRippleClickable(
      onTap: onClick,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        // Android `Modifier.border`처럼 테두리는 위에 그려지고 자리를 차지하지 않는다.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Android `Image`(ContentScale.Fit)처럼 버튼 너비에 맞춰 정사각형으로 그린다.
            AspectRatio(
              aspectRatio: 1,
              child: Image.asset(
                isSelected
                    ? status.selectedBadgeAsset
                    : status.defaultBadgeAsset,
                fit: BoxFit.contain,
              ),
            ),
            Text(
              status.text,
              style: AppTextStyles.bodySemiBold14.copyWith(
                color: isSelected ? AppColors.primary500 : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
