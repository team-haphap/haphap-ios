import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../data/model/home/my_application_card_model.dart';
import 'home_my_application_card.dart';

const _maxMyApplicationCardCount = 3;

/// "내 지원을 확인해보세요" 섹션 (Android `HomeMyApplicationSection.kt`에 대응).
class HomeMyApplicationSection extends StatelessWidget {
  const HomeMyApplicationSection({
    super.key,
    required this.myApplicationCardList,
    required this.onListCardClick,
    required this.onMoreClick,
  });

  final List<MyApplicationCardModel> myApplicationCardList;
  final ValueChanged<int> onListCardClick;
  final VoidCallback onMoreClick;

  @override
  Widget build(BuildContext context) {
    if (myApplicationCardList.isEmpty) return const SizedBox.shrink();

    final visible = myApplicationCardList
        .take(_maxMyApplicationCardCount)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.sub100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 디자인 title 행: 높이 34, 글자는 박스 안쪽에서 5 들어감.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: SizedBox(
                height: 34,
                child: Row(
                  children: [
                    Text(
                      '내 지원을 확인해보세요',
                      style: AppTextStyles.bodySemiBold18.copyWith(
                        color: AppColors.gray700,
                      ),
                    ),
                    const Spacer(),
                    NoRippleClickable(
                      onTap: onMoreClick,
                      child: SizedBox(
                        height: 34,
                        child: Center(
                          child: Text(
                            '전체보기',
                            style: AppTextStyles.captionMedium12.copyWith(
                              color: AppColors.gray300,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final card in visible) ...[
              const SizedBox(height: 8),
              HomeMyApplicationCard(
                imageUrl: card.logoImageUrl,
                companyName: card.companyName,
                title: card.title,
                category: card.category,
                stageName: card.currentStageStatus,
                dDay: card.dDayLabel,
                onCardClick: () => onListCardClick(card.id),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
