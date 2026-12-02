import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/widgets/skeleton/haphap_skeleton_box.dart';

/// Android `MyPageMenuItem.kt`에 대응.
class MyPageMenuItem extends StatelessWidget {
  const MyPageMenuItem({super.key, required this.text, required this.onClick});

  final String text;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onClick,
      child: _MenuRow(
        title: Text(
          text,
          style: AppTextStyles.bodySemiBold14.copyWith(
            color: AppColors.gray700,
          ),
        ),
      ),
    );
  }
}

/// Android `MyPageMenuSkeletonItem.kt`에 대응.
class MyPageMenuSkeletonItem extends StatelessWidget {
  const MyPageMenuSkeletonItem({super.key, required this.textWidth});

  final double textWidth;

  @override
  Widget build(BuildContext context) {
    return _MenuRow(title: HapHapSkeletonBox(width: textWidth, height: 12));
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.title});

  final Widget title;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: title),
            ),
            SvgPicture.asset('assets/icons/mypage/icn_arrow_right_gray_24.svg'),
          ],
        ),
      ),
    );
  }
}
