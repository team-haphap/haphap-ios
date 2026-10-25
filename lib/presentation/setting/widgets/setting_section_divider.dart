import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Android `SettingSectionDivider.kt`에 대응.
class SettingSectionDivider extends StatelessWidget {
  const SettingSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(height: 17),
        Divider(height: 1, thickness: 1, color: AppColors.gray200),
        SizedBox(height: 16),
      ],
    );
  }
}
