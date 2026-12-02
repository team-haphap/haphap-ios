import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// Android `JobDetailTopBar.kt`에 대응.
class JobDetailTopBar extends StatelessWidget {
  const JobDetailTopBar({
    super.key,
    required this.onBackClick,
    required this.onScrapClick,
    required this.onAlarmClick,
    required this.onMoreClick,
    this.isScrapActive = false,
    this.isAlarmActive = false,
  });

  final VoidCallback onBackClick;
  final VoidCallback onScrapClick;
  final VoidCallback onAlarmClick;
  final VoidCallback onMoreClick;
  final bool isScrapActive;
  final bool isAlarmActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.only(left: 5),
      child: Row(
        children: [
          NoRippleClickable(
            onTap: onBackClick,
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: SvgPicture.asset(
                'assets/icons/calendar/icn_chevron_left_30.svg',
                width: 30,
                height: 30,
                colorFilter: const ColorFilter.mode(
                  AppColors.gray800,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const Spacer(),
          NoRippleClickable(
            onTap: onScrapClick,
            child: SvgPicture.asset(
              isScrapActive
                  ? 'assets/icons/jobdetail/icn_scrap_selected_44.svg'
                  : 'assets/icons/jobdetail/icn_scrap_default_44.svg',
              width: 44,
              height: 44,
              colorFilter: ColorFilter.mode(
                isScrapActive ? AppColors.subRed : AppColors.gray700,
                BlendMode.srcIn,
              ),
            ),
          ),
          NoRippleClickable(
            onTap: onAlarmClick,
            child: SvgPicture.asset(
              isAlarmActive
                  ? 'assets/icons/jobdetail/icn_alarm_selected_44.svg'
                  : 'assets/icons/jobdetail/icn_alarm_default_44.svg',
              width: 44,
              height: 44,
            ),
          ),
          NoRippleClickable(
            onTap: onMoreClick,
            child: SvgPicture.asset(
              'assets/icons/jobdetail/icn_more_44.svg',
              width: 44,
              height: 44,
            ),
          ),
        ],
      ),
    );
  }
}
