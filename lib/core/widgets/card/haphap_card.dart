import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../extensions/no_ripple_clickable.dart';
import '../../type/card_type.dart';
import '../../type/status_chip_type.dart';
import '../chip/haphap_deadline_chip.dart';
import '../chip/haphap_status_chip.dart';
import '../image/url_image.dart';

/// 공고 카드 공용 컴포넌트. [CardType]에 따라 이미지 비율이 바뀐다.
///
/// @param category 직무 카테고리 (예: 개발/데이터)
/// @param stage 전형명 (예: 서류, 최종)
/// @param dDay 발표까지 남은 일수
/// @param company 회사명
/// @param description 공고명
class HapHapCard extends StatelessWidget {
  const HapHapCard({
    super.key,
    required this.type,
    required this.imageUrl,
    required this.category,
    required this.stage,
    required this.dDay,
    required this.company,
    required this.description,
    required this.onCardClick,
    this.categoryOnImage = false,
  });

  final CardType type;
  final String imageUrl;
  final String category;
  final String stage;
  final String dDay;
  final String company;
  final String description;
  final VoidCallback onCardClick;

  /// 홈 카드(디자인 New_Card) — 카테고리 칩을 이미지 왼쪽 아래에 겹치고,
  /// 아래에는 전형·D-day 칩만 한 줄로 둔다.
  final bool categoryOnImage;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onCardClick,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (categoryOnImage)
            _ImageWithCategory(image: _image(), category: category)
          else
            _image(),
          if (categoryOnImage)
            _bodyWithStageChip()
          else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Compose Row는 공간이 모자라면 자식을 줄이지만 Flutter Row는
                  // 카드 밖으로 넘친다. 칩을 Flexible로 감싸 카드 폭 안에서
                  // 줄어들고, 글자는 말줄임 없이 줄바꿈된다(Android와 같음).
                  LayoutBuilder(
                    builder: (context, constraints) => Row(
                      // Android Row 기본값(Top)처럼 칩이 줄바꿈돼도 위쪽에 맞춘다.
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 카테고리 칩은 쪼개지지 않게 원래 폭을 쓰고(Android Row와
                        // 같이 먼저 자리 잡음), D-day 칩이 남은 폭 안에서 줄바꿈된다.
                        // 카테고리가 비정상적으로 길어도 카드 밖으로 넘치지 않게
                        // 카드 폭의 절반까지만 쓴다.
                        if (category.trim().isNotEmpty)
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth / 2,
                            ),
                            child: HapHapStatusChip(
                              text: category,
                              type: StatusChipType.category,
                            ),
                          ),
                        const SizedBox(width: 4),
                        if (stage.trim().isNotEmpty || dDay.trim().isNotEmpty)
                          Flexible(
                            child: HapHapDeadlineChip(stage: stage, dDay: dDay),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          company,
                          style: AppTextStyles.bodySemiBold14.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.only(right: 28),
                          child: Text(
                            description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.captionSemiBold12.copyWith(
                              color: AppColors.gray500,
                            ),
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
    );
  }

  Widget _image() => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: AspectRatio(
      aspectRatio: type.imageRatio,
      child: UrlImage(url: imageUrl, fit: BoxFit.cover),
    ),
  );

  Widget _bodyWithStageChip() => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stage.trim().isNotEmpty || dDay.trim().isNotEmpty) ...[
          HapHapDeadlineChip(stage: stage, dDay: dDay, singleLine: true),
          const SizedBox(height: 2),
        ],
        // 디자인 New_Card: 회사명·공고명 묶음은 좌우 4.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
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
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.captionSemiBold12.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// 디자인 New_Card: 카테고리 칩은 이미지 왼쪽에서 4, 아래에서 7 떨어진 곳.
class _ImageWithCategory extends StatelessWidget {
  const _ImageWithCategory({required this.image, required this.category});

  final Widget image;
  final String category;

  @override
  Widget build(BuildContext context) {
    if (category.trim().isEmpty) return image;
    return Stack(
      children: [
        image,
        Positioned(
          left: 4,
          right: 4,
          bottom: 7,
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
    );
  }
}
