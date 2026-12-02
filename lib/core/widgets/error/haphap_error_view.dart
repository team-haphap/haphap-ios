import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// 에러 처리 뷰(디자인 '에러처리뷰') — 화면을 불러오지 못했을 때 본문 자리에
/// 보여준다. 위에서 157(헤더 아래) 지점에 제목·빨간 경고 아이콘·안내 문구.
class HapHapErrorView extends StatelessWidget {
  const HapHapErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 157, 20, 24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              '문제가 발생했어요!',
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitleBold24.copyWith(
                color: AppColors.gray800,
              ),
            ),
            const SizedBox(height: 24 + 3), // 제목 칸 34 = 글자 31 + 3.
            SvgPicture.asset(
              'assets/icons/common/icn_alert.svg',
              width: 53,
              height: 53,
              colorFilter: const ColorFilter.mode(
                AppColors.subRed,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '일시적인 오류가 발생했어요\n잠시 후 다시 시도해주세요',
              textAlign: TextAlign.center,
              style: AppTextStyles.captionSemiBold12.copyWith(
                color: AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
