import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';

/// 포인트 칩 (Android `HomePointChip.kt`에 대응).
class HomePointChip extends StatelessWidget {
  const HomePointChip({
    super.key,
    required this.point,
    required this.onPointClick,
  });

  final int point;
  final VoidCallback onPointClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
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
              '${_formatWithComma(point)}P',
              style: AppTextStyles.bodyMedium14.copyWith(
                color: AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotlin `"%,d".format(point)`에 대응 — 세 자리마다 콤마.
String _formatWithComma(int value) {
  return value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}
