import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';

class PassCardSaveButton extends StatelessWidget {
  const PassCardSaveButton({
    super.key,
    required this.enabled,
    required this.isSaving,
    required this.onClick,
  });

  final bool enabled;
  final bool isSaving;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        HapHapBasicButton(
          text: '저장하기',
          textStyle: AppTextStyles.bodyBold18,
          colorType: HapHapButtonTypePrimary(enabled: enabled),
          backgroundColor: AppColors.primary100,
          onClick: onClick,
        ),
        if (isSaving)
          const Positioned(
            right: 10,
            child: IgnorePointer(
              child: SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
