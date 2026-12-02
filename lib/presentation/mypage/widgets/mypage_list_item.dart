import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/type/status_chip_type.dart';
import '../../../core/widgets/chip/haphap_status_chip.dart';
import '../../../core/widgets/image/url_image.dart';

/// 로고·기업명·칩·제목이 들어가는 마이페이지 목록 카드(찜, 합격카드 보관함,
/// 합격 인증 반려 목록 공통). Android `ScrapItem.kt` / `PassCardStorageItem.kt`
/// / `PassCertificationItem.kt`에 대응.
class MyPageListItem extends StatelessWidget {
  const MyPageListItem({
    super.key,
    required this.imageUrl,
    required this.companyName,
    required this.chipText,
    required this.title,
    required this.trailing,
    required this.onItemClick,
  });

  final String imageUrl;
  final String companyName;
  final String chipText;
  final String title;
  final Widget trailing;
  final VoidCallback onItemClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onItemClick,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.gray100),
                borderRadius: BorderRadius.circular(6),
              ),
              clipBehavior: Clip.antiAlias,
              child: UrlImage(url: imageUrl, fit: BoxFit.cover),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          companyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.captionMedium12.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                      ),
                      if (chipText.isNotEmpty) ...[
                        const SizedBox(width: 2),
                        HapHapStatusChip(
                          text: chipText,
                          type: StatusChipType.category,
                          singleLine: true,
                        ),
                      ],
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
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// 오른쪽 화살표(보관함·반려 목록).
class MyPageListArrow extends StatelessWidget {
  const MyPageListArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/common/icn_arrow_right_24.svg',
      width: 24,
      height: 24,
      colorFilter: const ColorFilter.mode(AppColors.gray500, BlendMode.srcIn),
    );
  }
}

/// 찜 하트 버튼. 누르는 범위를 넉넉히 잡아 카드 이동과 겹치지 않게 한다.
class ScrapHeartButton extends StatelessWidget {
  const ScrapHeartButton({
    super.key,
    required this.isScrapped,
    required this.onClick,
  });

  final bool isScrapped;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClick,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 0, 6),
        child: SvgPicture.asset(
          'assets/icons/mypage/icn_scrap_24.svg',
          colorFilter: ColorFilter.mode(
            isScrapped ? AppColors.subRed : AppColors.gray200,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
