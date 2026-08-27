import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../domain/entity/home/home_summary_entity.dart';

/// 현황 요약 카드 3종 (Android `HomeCountCardSection.kt`에 대응).
class HomeCountCardSection extends StatelessWidget {
  const HomeCountCardSection({super.key, required this.summary});

  final HomeSummaryEntity summary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _HomeCountCard(
              imageAsset: 'assets/images/home/illust_shared_result.png',
              labelBold: '누적 공유',
              labelMedium: '결과',
              count: summary.sharedResultCount,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _HomeCountCard(
              imageAsset: 'assets/images/home/illust_ongoing.png',
              labelBold: '진행 중인',
              labelMedium: '공고',
              count: summary.ongoingJobCount,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _HomeCountCard(
              imageAsset: 'assets/images/home/illust_announced_today.png',
              labelBold: '오늘 발표된',
              labelMedium: '공고',
              count: summary.announcedTodayCount,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCountCard extends StatelessWidget {
  const _HomeCountCard({
    required this.imageAsset,
    required this.labelBold,
    required this.labelMedium,
    required this.count,
  });

  final String imageAsset;
  final String labelBold;
  final String labelMedium;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: AppColors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 100 / 62,
              child: Image.asset(imageAsset, fit: BoxFit.cover),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gray100, width: 1),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              padding: const EdgeInsets.only(
                left: 10,
                right: 10,
                top: 6,
                bottom: 4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        labelBold,
                        style: AppTextStyles.captionBold12.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        labelMedium,
                        style: AppTextStyles.captionMedium12.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$count',
                        style: AppTextStyles.subtitleSemiBold24.copyWith(
                          color: AppColors.primary500,
                        ),
                      ),
                      Text(
                        '개',
                        style: AppTextStyles.bodyBold18.copyWith(
                          color: AppColors.primary100,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
