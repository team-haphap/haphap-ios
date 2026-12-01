import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/type/info_chip_type.dart';
import '../../../core/widgets/chip/haphap_info_chip.dart';
import '../../../core/widgets/image/url_image.dart';

/// "내 지원" 카드 (Android `HomeMyApplicationCard.kt`에 대응).
class HomeMyApplicationCard extends StatelessWidget {
  const HomeMyApplicationCard({
    super.key,
    required this.imageUrl,
    required this.companyName,
    required this.title,
    required this.category,
    required this.stageName,
    required this.dDay,
    required this.onCardClick,
  });

  final String imageUrl;
  final String companyName;
  final String title;
  final String category;

  /// null이면 "마감" 칩, 빈 문자열이면 칩을 표시하지 않는다.
  final String? stageName;
  final String dDay;
  final VoidCallback onCardClick;

  @override
  Widget build(BuildContext context) {
    final stageName = this.stageName;

    return NoRippleClickable(
      onTap: onCardClick,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: AppColors.gray100, width: 1),
                // 디자인: 로고 박스 radius 5(테두리와 이미지 같은 곡률).
                borderRadius: BorderRadius.circular(5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: UrlImage(url: imageUrl, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      // 회사명이 아주 길어도 D-day 영역을 밀어내지 않게 말줄임.
                      Flexible(
                        child: Text(
                          companyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySemiBold14.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.captionMedium12.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (stageName == null)
                    const HapHapInfoChip(
                      chipText: '마감',
                      type: InfoChipType.closed,
                    )
                  else if (stageName.trim().isNotEmpty)
                    HapHapInfoChip(
                      chipText: stageName,
                      type: InfoChipType.expected,
                    ),
                ],
              ),
            ),
            // Android `4e4b66a6` — 공고명과 D-day 사이 간격.
            const SizedBox(width: 15),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Text(
                dDay,
                style: AppTextStyles.captionMedium10.copyWith(
                  color: AppColors.gray700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
