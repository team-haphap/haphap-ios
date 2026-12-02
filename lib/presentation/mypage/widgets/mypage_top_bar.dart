import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';

/// Android `MyPageTopBar.kt`에 대응. 뒤로가기·화면명·알림·설정.
class MyPageTopBar extends StatelessWidget {
  const MyPageTopBar({
    super.key,
    required this.onBackClick,
    required this.onAlarmClick,
    required this.onSettingClick,
    this.isLoading = false,
    this.alarmCount = 0,
  });

  final VoidCallback onBackClick;
  final VoidCallback onAlarmClick;
  final VoidCallback onSettingClick;
  final bool isLoading;
  final int alarmCount;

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
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: isLoading
                  ? const HapHapSkeletonBox(width: 95, height: 17)
                  : Text(
                      '마이페이지',
                      style: AppTextStyles.subtitleBold20.copyWith(
                        color: AppColors.gray800,
                      ),
                    ),
            ),
          ),
          NoRippleClickable(
            onTap: onAlarmClick,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset('assets/icons/mypage/icn_bell_32.svg'),
                  if (alarmCount > 0)
                    Positioned(
                      top: 1,
                      right: 1,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 15,
                          minHeight: 15,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.primary500,
                          borderRadius: BorderRadius.all(Radius.circular(100)),
                        ),
                        child: Text(
                          alarmCount > 99 ? '99+' : '$alarmCount',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.captionSemiBold10.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          NoRippleClickable(
            onTap: onSettingClick,
            child: SvgPicture.asset('assets/icons/mypage/icn_setting_32.svg'),
          ),
        ],
      ),
    );
  }
}
