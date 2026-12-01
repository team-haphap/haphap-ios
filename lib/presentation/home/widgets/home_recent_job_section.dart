import 'package:flutter/material.dart';

import '../../../core/type/card_type.dart';
import '../../../core/widgets/card/haphap_card.dart';
import '../../../data/model/home/recent_job_card_model.dart';
import 'home_card_title.dart';

const _maxRecentCardCount = 10;

/// "최근 내가 본 공고" 섹션 (Android `HomeRecentJobSection.kt`에 대응).
class HomeRecentJobSection extends StatelessWidget {
  const HomeRecentJobSection({
    super.key,
    required this.recentJobCardList,
    required this.onRecentCardClick,
  });

  final List<RecentJobCardModel> recentJobCardList;
  final ValueChanged<int> onRecentCardClick;

  @override
  Widget build(BuildContext context) {
    final visible = recentJobCardList.take(_maxRecentCardCount).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          const HomeCardTitle(
            title: '최근 내가 본 공고',
            description: '최근에 살펴본 공고를 모아봤어요',
          ),
          const SizedBox(height: 14),
          // Android `LazyRow(Modifier.fillMaxWidth())`처럼 전체 폭을 차지해야 카드가
          // 왼쪽부터 채워진다(감싸지 않으면 Column이 가운데로 정렬한다).
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < visible.length; i++) ...[
                      if (i > 0) const SizedBox(width: 5),
                      SizedBox(
                        width: 155,
                        child: HapHapCard(
                          categoryOnImage: true,
                          type: CardType.big,
                          imageUrl: visible[i].logoImageUrl,
                          category: visible[i].category,
                          stage: visible[i].nextStage,
                          dDay: visible[i].dDayLabel,
                          company: visible[i].companyName,
                          description: visible[i].title,
                          onCardClick: () => onRecentCardClick(visible[i].id),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
