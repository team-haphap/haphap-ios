import 'package:flutter/material.dart';

import '../../../core/type/card_type.dart';
import '../../../core/widgets/card/haphap_card.dart';
import '../../../domain/entity/home/recent_result_job_entity.dart';
import 'home_empty.dart';

const _maxRecentCardCount = 8;

/// "최근 결과가 올라온 공고" 가로 리스트 (Android `HomeRecentCardSection.kt`에 대응).
class HomeRecentCardSection extends StatelessWidget {
  const HomeRecentCardSection({
    super.key,
    required this.recentResultJobs,
    required this.onCardClick,
  });

  final List<RecentResultJobEntity> recentResultJobs;
  final ValueChanged<RecentResultJobEntity> onCardClick;

  @override
  Widget build(BuildContext context) {
    if (recentResultJobs.isEmpty) {
      return const HomeEmpty(text: '최근 결과가 올라온 공고가 없습니다');
    }

    final visible = recentResultJobs.take(_maxRecentCardCount).toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final job in visible)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 186,
                  child: HapHapCard(
                    type: CardType.big,
                    imageUrl: job.imageUrl,
                    text: job.category.label,
                    stage: job.stageLabel.replaceFirst(RegExp(r'\s*발표$'), ''),
                    dDay: job.dDay,
                    company: job.company,
                    description: job.title,
                    onCardClick: () => onCardClick(job),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
