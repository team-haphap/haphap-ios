import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import 'home_point_chip.dart';

/// 홈 상단바 — 로고 / 포인트 / 프로필 (Android `HomeTopBar.kt`에 대응).
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.point,
    required this.onPointClick,
    required this.onProfileClick,
  });

  final int point;
  final VoidCallback onPointClick;
  final VoidCallback onProfileClick;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          SvgPicture.asset('assets/icons/home/logo_wordmark.svg', height: 20),
          const Spacer(),
          HomePointChip(point: point, onPointClick: onPointClick),
          const SizedBox(width: 6),
          NoRippleClickable(
            onTap: onProfileClick,
            child: SvgPicture.asset(
              'assets/icons/nav/icn_my.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(
                AppColors.gray500,
                BlendMode.srcIn,
              ),
              semanticsLabel: '프로필',
            ),
          ),
        ],
      ),
    );
  }
}
