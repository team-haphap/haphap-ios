import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// Android `MyPageAnnouncementBanner.kt`에 대응. 이번 주 발표 예상 공고 배너.
class MyPageAnnouncementBanner extends StatelessWidget {
  const MyPageAnnouncementBanner({super.key, required this.onBannerClick});

  final VoidCallback onBannerClick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: NoRippleClickable(
        onTap: onBannerClick,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.gray600,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              SvgPicture.asset('assets/icons/mypage/icn_banner_bell_24.svg'),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  '이번 주 발표가 예상되는 공고가 있어요.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionSemiBold12.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
              SvgPicture.asset(
                'assets/icons/mypage/icn_arrow_right_light_24.svg',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
