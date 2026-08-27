import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/type/status_chip_type.dart';
import '../../../core/widgets/chip/haphap_status_chip.dart';
import '../../../core/widgets/image/url_image.dart';

/// 리스트형 공고 카드 (Android `HomeListCardComponent.kt`에 대응).
class HomeListCardComponent extends StatelessWidget {
  const HomeListCardComponent({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.companyName,
    required this.category,
    required this.stageName,
    required this.onCardClick,
  });

  final String imageUrl;
  final String title;
  final String companyName;
  final String category;
  final String stageName;
  final VoidCallback onCardClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onCardClick,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.gray100, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: UrlImage(
                  url: imageUrl,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        companyName,
                        style: AppTextStyles.captionMedium12.copyWith(
                          color: AppColors.gray700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      HapHapStatusChip(
                        text: category,
                        type: StatusChipType.category,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySemiBold14.copyWith(
                      color: AppColors.gray700,
                    ),
                  ),
                  Text(
                    '$stageName 발표 예상',
                    style: AppTextStyles.captionRegular10.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SvgPicture.asset(
              'assets/icons/common/icn_arrow_right_24.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                AppColors.gray500,
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
