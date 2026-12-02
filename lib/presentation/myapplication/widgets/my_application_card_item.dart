import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/type/info_chip_type.dart';
import '../../../core/widgets/chip/haphap_info_chip.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../data/model/myapplication/my_application_model.dart';

/// Android `MyApplicationCardItem.kt`에 대응.
class MyApplicationCardItem extends StatelessWidget {
  const MyApplicationCardItem({
    super.key,
    required this.application,
    required this.onClick,
  });

  final MyApplicationModel application;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onClick,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          border: Border.all(color: AppColors.gray100),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    application.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySemiBold14.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                  Text(
                    application.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySemiBold14.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: '현재 전형',
                    chipText: application.currentStage,
                    chipType: application.isClosed
                        ? InfoChipType.closedDarkness
                        : InfoChipType.expected,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    label: '내 결과',
                    chipText: application.result,
                    chipType: InfoChipType.expected,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.gray100),
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: UrlImage(url: application.logoImageUrl, fit: BoxFit.cover),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.chipText,
    required this.chipType,
  });

  final String label;
  final String chipText;
  final InfoChipType chipType;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 45,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.captionMedium12.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: HapHapInfoChip(chipText: chipText, type: chipType),
        ),
      ],
    );
  }
}
