import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// Android `MyPageTopBar.kt`에 대응.
class MyPageTopBar extends StatelessWidget {
  const MyPageTopBar({
    super.key,
    required this.onBackClick,
    required this.onSettingClick,
    this.isText = true,
  });

  final VoidCallback onBackClick;
  final VoidCallback onSettingClick;
  final bool isText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          NoRippleClickable(
            onTap: onBackClick,
            child: SvgPicture.asset('assets/icons/common/icn_back_30.svg'),
          ),
          const SizedBox(width: 10),
          if (isText)
            Text(
              '마이페이지',
              style: AppTextStyles.subtitleBold20.copyWith(
                color: AppColors.gray800,
              ),
            ),
          const Spacer(),
          NoRippleClickable(
            onTap: onSettingClick,
            child: SvgPicture.asset('assets/icons/mypage/icn_setting_32.svg'),
          ),
        ],
      ),
    );
  }
}
