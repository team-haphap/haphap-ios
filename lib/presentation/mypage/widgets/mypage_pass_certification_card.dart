import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../type/pass_certification_type.dart';

/// Android `MyPagePassCertificationCard.kt`에 대응. 반려/승인 카드.
/// 0건이면 버튼이 회색이 되고, 누르면 [onDisabledButtonClick]으로 토스트.
class MyPagePassCertificationCard extends StatelessWidget {
  const MyPagePassCertificationCard({
    super.key,
    required this.type,
    required this.count,
    required this.onEnabledButtonClick,
    required this.onDisabledButtonClick,
  });

  final PassCertificationType type;
  final int count;
  final VoidCallback onEnabledButtonClick;
  final VoidCallback onDisabledButtonClick;

  @override
  Widget build(BuildContext context) {
    final isActive = count > 0;
    return Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: type.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: SvgPicture.asset(type.iconAsset, width: 15, height: 15),
          ),
          const SizedBox(height: 4),
          Text(
            isActive ? type.activeTitle(count) : type.emptyTitle,
            style: AppTextStyles.bodySemiBold13.copyWith(
              color: type.pointColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isActive ? type.activeDescription : type.emptyDescription,
            style: AppTextStyles.captionRegular10.copyWith(
              color: AppColors.gray500,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 12),
          NoRippleClickable(
            onTap: isActive ? onEnabledButtonClick : onDisabledButtonClick,
            child: Container(
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActive ? type.activeButtonColor : AppColors.gray400,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                type.buttonText,
                style: AppTextStyles.captionSemiBold10.copyWith(
                  color: AppColors.gray50,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
