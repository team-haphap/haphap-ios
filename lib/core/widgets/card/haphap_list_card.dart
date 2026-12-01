import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../extensions/no_ripple_clickable.dart';
import '../../type/status_chip_type.dart';
import '../chip/haphap_deadline_chip.dart';
import '../chip/haphap_status_chip.dart';
import '../image/url_image.dart';

/// 공고 리스트 카드 (디자인 '공고 리스트 플로우' card, 155x148 기준).
///
/// - 위: 기업 이미지(155:74) + 왼쪽 아래 카테고리 칩
/// - 아래(회색 영역): 전형·D-day 칩 → 기업명 → 공고명(1줄 말줄임)
/// - 마감 공고는 회색 [마감] 칩만 보인다(디자인 '마감 UI').
class HapHapListCard extends StatelessWidget {
  const HapHapListCard({
    super.key,
    required this.imageUrl,
    required this.category,
    required this.stage,
    required this.dDay,
    required this.company,
    required this.title,
    required this.onCardClick,
  });

  final String imageUrl;
  final String category;

  /// 다음 전형명. 비어 있고 [dDay]가 '마감'이면 마감 공고.
  final String stage;
  final String dDay;
  final String company;
  final String title;
  final VoidCallback onCardClick;

  static const _imageRatio = 155 / 74;
  static const _chipHeight = 17.0;

  bool get _isClosed => dDay.trim() == '마감';

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onCardClick,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: _imageRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  UrlImage(url: imageUrl, fit: BoxFit.cover),
                  if (category.trim().isNotEmpty)
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 8,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: HapHapStatusChip(
                          text: category,
                          type: StatusChipType.category,
                          singleLine: true,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              color: AppColors.gray100,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 칩이 없는 공고도 카드 높이가 같도록 칩 자리는 남겨 둔다.
                  ConstrainedBox(
                    // 기본 17, 글자를 키우면 칩 높이만큼 늘어난다.
                    constraints: const BoxConstraints(minHeight: _chipHeight),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _stageChip(),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySemiBold14.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.captionSemiBold12.copyWith(
                            color: AppColors.gray600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stageChip() {
    if (_isClosed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.gray500,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          '마감',
          style: AppTextStyles.captionMedium10.copyWith(
            color: AppColors.gray100,
          ),
        ),
      );
    }
    if (stage.trim().isEmpty && dDay.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return HapHapDeadlineChip(
      stage: stage,
      dDay: dDay,
      singleLine: true,
      backgroundColor: AppColors.white,
    );
  }
}
