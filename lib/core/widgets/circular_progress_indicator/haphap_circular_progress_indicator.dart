import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class HapHapCircularProgressIndicator extends StatelessWidget {
  const HapHapCircularProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    // Material3 Compose `CircularProgressIndicator` 기본 크기(40dp)에 맞춘다.
    return const Center(
      child: SizedBox(
        width: 40,
        height: 40,
        child: CircularProgressIndicator(color: AppColors.gray500),
      ),
    );
  }
}
