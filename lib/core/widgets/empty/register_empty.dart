import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../extensions/no_ripple_clickable.dart';
import '../../type/status_chip_type.dart';
import '../chip/haphap_status_chip.dart';

/// Android `RegisterEmpty.kt`에 대응. 등록하기를 유도하는 빈 화면.
/// [description]은 "등록하기" 칩 뒤에 이어지는 문구("를 통해 ~").
class RegisterEmpty extends StatelessWidget {
  const RegisterEmpty({
    super.key,
    required this.title,
    required this.description,
    required this.onRegisterClick,
    this.spacing = 14,
  });

  final String title;
  final String description;
  final VoidCallback onRegisterClick;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.captionSemiBold12;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: style.copyWith(color: AppColors.gray400)),
        SizedBox(height: spacing),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NoRippleClickable(
              onTap: onRegisterClick,
              child: const HapHapStatusChip(
                text: '등록하기',
                type: StatusChipType.category,
                singleLine: true,
              ),
            ),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                description,
                style: style.copyWith(color: AppColors.gray500),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
