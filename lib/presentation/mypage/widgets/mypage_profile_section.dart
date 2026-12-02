import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/widgets/image/url_image.dart';

const defaultProfileImageAsset = 'assets/images/mypage/img_profile_default.png';

/// Android `MyPageProfileSection.kt`에 대응. 프로필 사진·닉네임·포인트.
class MyPageProfileSection extends StatelessWidget {
  const MyPageProfileSection({
    super.key,
    required this.profileImageUrl,
    required this.nickname,
    required this.point,
    required this.onProfileEditClick,
    required this.onPointClick,
  });

  final String profileImageUrl;
  final String nickname;
  final int point;
  final VoidCallback onProfileEditClick;
  final VoidCallback onPointClick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          ClipOval(
            child: UrlImage(
              url: profileImageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              placeholderAsset: defaultProfileImageAsset,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$nickname님',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitleBold22.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                const SizedBox(height: 2),
                NoRippleClickable(
                  onTap: onProfileEditClick,
                  child: Text(
                    '프로필 수정하러 가기',
                    style: AppTextStyles.captionMedium12.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                ),
              ],
            ),
          ),
          NoRippleClickable(
            onTap: onPointClick,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/home/icn_point_14.svg',
                    width: 14,
                    height: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${formatPoint(point)}P',
                    style: AppTextStyles.bodyMedium14.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 1234 → "1,234".
String formatPoint(int point) {
  final digits = point.abs().toString();
  final buffer = StringBuffer(point < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
