import 'package:flutter/material.dart';

import '../../../domain/entity/home/today_expected_job_entity.dart';
import 'home_empty.dart';
import 'home_list_card_component.dart';

const _maxTodayExpectedCardCount = 3;

/// "오늘 발표 예상 공고" 리스트 (Android `HomeListCardSection.kt`에 대응).
class HomeListCardSection extends StatelessWidget {
  const HomeListCardSection({
    super.key,
    required this.todayExpectedJobs,
    required this.onCardClick,
  });

  final List<TodayExpectedJobEntity> todayExpectedJobs;
  final ValueChanged<TodayExpectedJobEntity> onCardClick;

  @override
  Widget build(BuildContext context) {
    if (todayExpectedJobs.isEmpty) {
      return const HomeEmpty(text: '오늘 발표 예상 공고가 없습니다');
    }

    final visible = todayExpectedJobs.take(_maxTodayExpectedCardCount).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                HomeListCardComponent(
                  imageUrl: visible[i].imageUrl,
                  title: visible[i].title,
                  companyName: visible[i].company,
                  category: visible[i].category.label,
                  stageName: visible[i].expectedStage,
                  onCardClick: () => onCardClick(visible[i]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }
}
