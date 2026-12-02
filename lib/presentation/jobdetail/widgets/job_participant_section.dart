import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/status_chip_type.dart';
import '../../../core/widgets/chip/haphap_status_chip.dart';
import '../../../core/widgets/image/url_image.dart';

/// Android `JobParticipantSection.kt`에 대응.
class JobParticipantSection extends StatelessWidget {
  const JobParticipantSection({
    super.key,
    required this.registeredCount,
    required this.profileImages,
    required this.additionalCount,
  });

  final int registeredCount;
  final List<String> profileImages;
  final int additionalCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/jobdetail/img_fire.png',
                width: 20,
                height: 20,
              ),
              Text(
                '$registeredCount명 등록 중!',
                style: AppTextStyles.bodyBold18.copyWith(
                  color: AppColors.gray800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '이 공고에 지원한 사람들이 자신의 전형 결과를 등록하고 있어요.',
            style: AppTextStyles.captionMedium12.copyWith(
              color: AppColors.gray600,
            ),
          ),
          if (registeredCount > 0 && profileImages.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _OverlappingAvatars(urls: profileImages.take(4).toList()),
                const SizedBox(width: 12),
                if (additionalCount > 0)
                  HapHapStatusChip(
                    text: '+$additionalCount',
                    type: StatusChipType.count,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

const _avatarSize = 36.0;
const _avatarOverlap = 10.0;

/// Compose `Row(horizontalArrangement = spacedBy((-10).dp))`에 대응 —
/// Flutter의 [Padding]은 음수를 허용하지 않아 [Stack]으로 겹친다.
class _OverlappingAvatars extends StatelessWidget {
  const _OverlappingAvatars({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    final step = _avatarSize - _avatarOverlap;
    final width = urls.isEmpty ? 0.0 : _avatarSize + (urls.length - 1) * step;

    return SizedBox(
      width: width,
      height: _avatarSize,
      child: Stack(
        children: [
          for (final entry in urls.indexed)
            Positioned(
              left: entry.$1 * step,
              child: Container(
                width: _avatarSize,
                height: _avatarSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 1),
                ),
                child: ClipOval(
                  child: UrlImage(
                    url: entry.$2,
                    width: _avatarSize,
                    height: _avatarSize,
                    placeholderAsset: 'assets/images/jobdetail/img_profile.png',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
