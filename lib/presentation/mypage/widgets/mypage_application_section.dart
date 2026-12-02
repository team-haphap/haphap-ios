import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/type/info_chip_type.dart';
import '../../../core/widgets/chip/haphap_info_chip.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../data/model/mypage/mypage_summary_model.dart';

const _cardWidth = 289.0;
const _cardHeight = 88.0;

/// Android `MyPageApplicationSection.kt`에 대응. 내 지원 내역 미리보기.
/// 1개면 화면 폭 카드, 2개 이상이면 가로 스크롤 + 스와이프 인디케이터.
class MyPageApplicationSection extends StatefulWidget {
  const MyPageApplicationSection({
    super.key,
    required this.applicationList,
    required this.onApplicationClick,
    required this.onMoreClick,
  });

  final List<MyRecentApplicationModel> applicationList;
  final ValueChanged<int> onApplicationClick;
  final VoidCallback onMoreClick;

  @override
  State<MyPageApplicationSection> createState() =>
      _MyPageApplicationSectionState();
}

class _MyPageApplicationSectionState extends State<MyPageApplicationSection> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.applicationList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '내 지원 내역',
                  style: AppTextStyles.bodySemiBold14.copyWith(
                    color: AppColors.gray700,
                  ),
                ),
              ),
              NoRippleClickable(
                onTap: widget.onMoreClick,
                child: Text(
                  '전체보기',
                  style: AppTextStyles.captionMedium12.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (list.length == 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _ApplicationCard(
              application: list.first,
              onClick: () => widget.onApplicationClick(list.first.id),
            ),
          )
        else
          SizedBox(
            height: _cardHeight,
            child: ListView.separated(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => SizedBox(
                width: _cardWidth,
                child: _ApplicationCard(
                  application: list[index],
                  onClick: () => widget.onApplicationClick(list[index].id),
                ),
              ),
            ),
          ),
        if (list.length >= 2) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 7),
            child: _ScrollIndicator(
              controller: _scrollController,
              itemCount: list.length,
            ),
          ),
        ],
      ],
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application, required this.onClick});

  final MyRecentApplicationModel application;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    return NoRippleClickable(
      onTap: onClick,
      child: Container(
        height: _cardHeight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          border: Border.all(color: AppColors.gray100),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    application.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySemiBold14.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: HapHapInfoChip(
                          chipText: application.stageName,
                          type: InfoChipType.expected,
                        ),
                      ),
                      const SizedBox(width: 6),
                      HapHapInfoChip(
                        chipText: '${application.participantCount}명 참여중',
                        type: InfoChipType.count,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${application.appliedDate} 지원',
                    style: AppTextStyles.captionRegular10.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 3),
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

/// 미리보기 수 기준 비율의 막대가 스크롤 위치를 따라 움직인다.
class _ScrollIndicator extends StatelessWidget {
  const _ScrollIndicator({required this.controller, required this.itemCount});

  final ScrollController controller;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final thumbWidth = width / itemCount;
        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            var progress = 0.0;
            if (controller.hasClients &&
                controller.position.hasContentDimensions &&
                controller.position.maxScrollExtent > 0) {
              progress =
                  (controller.offset / controller.position.maxScrollExtent)
                      .clamp(0.0, 1.0);
            }
            return Container(
              height: 2,
              decoration: BoxDecoration(
                color: AppColors.gray200,
                borderRadius: BorderRadius.circular(1),
              ),
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(left: (width - thumbWidth) * progress),
                child: Container(
                  width: thumbWidth,
                  decoration: BoxDecoration(
                    color: AppColors.gray700,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
