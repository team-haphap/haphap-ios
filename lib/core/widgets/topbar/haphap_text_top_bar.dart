import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../extensions/no_ripple_clickable.dart';
import '../skeleton/haphap_skeleton_box.dart';

/// Android `HapHapTextTopBar.kt`에 대응. 뒤로가기 + 화면명.
class HapHapTextTopBar extends StatelessWidget {
  const HapHapTextTopBar({
    super.key,
    required this.text,
    required this.onBackClick,
    this.horizontalPadding = 20,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback onBackClick;
  final double horizontalPadding;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 10,
      ),
      child: Row(
        children: [
          NoRippleClickable(
            onTap: onBackClick,
            child: SvgPicture.asset('assets/icons/common/icn_back_30.svg'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: isLoading
                ? const Align(
                    alignment: Alignment.centerLeft,
                    child: HapHapSkeletonBox(width: 140, height: 17),
                  )
                : Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.subtitleBold20.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
