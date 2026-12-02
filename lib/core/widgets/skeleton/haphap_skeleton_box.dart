import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Android `HapHapSkeletonBox.kt`에 대응. 불러오는 동안 자리를 잡아 두는 회색 박스.
class HapHapSkeletonBox extends StatelessWidget {
  const HapHapSkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = 4,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.gray100,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(radius),
      ),
    );
  }
}
