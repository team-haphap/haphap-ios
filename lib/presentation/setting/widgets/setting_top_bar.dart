import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// Android `SettingTopBar.kt`에 대응.
class SettingTopBar extends StatelessWidget {
  const SettingTopBar({
    super.key,
    required this.onBackClick,
    this.isText = true,
    this.title = '설정',
  });

  final VoidCallback onBackClick;
  final bool isText;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Row(
        children: [
          NoRippleClickable(
            onTap: onBackClick,
            child: SvgPicture.asset('assets/icons/common/icn_back_30.svg'),
          ),
          const SizedBox(width: 10),
          if (isText)
            Text(
              title,
              style: AppTextStyles.subtitleBold20.copyWith(
                color: AppColors.gray800,
              ),
            ),
        ],
      ),
    );
  }
}
