import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';

/// 에러 처리 뷰(디자인 '에러처리뷰') — 화면을 불러오지 못했을 때 본문 자리에
/// 보여준다. 제목·빨간 경고 아이콘·안내 문구.
///
/// 기본은 디자인처럼 헤더 아래 157 지점부터. 화면 일부(캘린더 아래 목록 등)에
/// 넣을 때는 [center]로 가운데에, 배경색은 [backgroundColor]로 맞춘다.
class HapHapErrorView extends StatelessWidget {
  const HapHapErrorView({
    super.key,
    this.topPadding = 157,
    this.center = false,
    this.backgroundColor = AppColors.white,
  });

  final double topPadding;
  final bool center;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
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
    );
    return ColoredBox(
      color: backgroundColor,
      child: center
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: content,
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, topPadding, 20, 24),
              child: content,
            ),
    );
  }
}
