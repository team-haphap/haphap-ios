import 'package:flutter/material.dart';

import '../../../core/type/card_type.dart';
import '../../../core/type/button_type.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/circular_progress_indicator/haphap_circular_progress_indicator.dart';
import '../../../core/widgets/card/haphap_card.dart';
import '../../../core/widgets/chip/haphap_category_chip_list.dart';
import '../../../data/model/home/popular_job_card_model.dart';
import '../../../domain/entity/home/job_category.dart';
import 'home_card_title.dart';
import 'home_empty.dart';

const _maxPopularCardCount = 10;

/// "다른 사용자들이 많이 보는 공고" 섹션 (Android `HomePopularJobSection.kt`에 대응).
class HomePopularJobSection extends StatefulWidget {
  const HomePopularJobSection({
    super.key,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
    required this.popularJobCardList,
    required this.selectedCategories,
    required this.onFilterClick,
    required this.onPopularCardClick,
  });

  final bool isLoading;
  final bool hasError;
  final VoidCallback onRetry;
  final List<PopularJobCardModel> popularJobCardList;

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final ValueChanged<String> onFilterClick;
  final ValueChanged<int> onPopularCardClick;

  @override
  State<HomePopularJobSection> createState() => _HomePopularJobSectionState();
}

class _HomePopularJobSectionState extends State<HomePopularJobSection> {
  final _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant HomePopularJobSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Android `LaunchedEffect(popularJobCardList) { scrollToItem(0) }`에 대응.
    if (oldWidget.popularJobCardList != widget.popularJobCardList &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.popularJobCardList
        .take(_maxPopularCardCount)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          const HomeCardTitle(
            title: '다른 사용자들이 많이 보는 공고',
            description: '다른 사용자들의 관심 공고를 확인해보세요',
          ),
          const SizedBox(height: 12),
          HapHapCategoryChipList(
            selectedCategories: widget.selectedCategories,
            onFilterClick: widget.onFilterClick,
          ),
          const SizedBox(height: 14),
          if (widget.hasError) ...[
            const HomeEmpty(text: '공고를 불러오지 못했어요'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: HapHapBasicButton(
                text: '다시 시도',
                textStyle: AppTextStyles.captionSemiBold12,
                colorType: const HapHapButtonTypePrimary(),
                onClick: widget.onRetry,
              ),
            ),
          ] else if (widget.isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: HapHapCircularProgressIndicator(),
            )
          else if (visible.isEmpty)
            HomeEmpty(
              text: widget.selectedCategories.isEmpty
                  ? '최근 결과가 올라온 공고가 없습니다'
                  : '선택한 카테고리의 공고가 없습니다',
            )
          else
            // Android `LazyRow(Modifier.fillMaxWidth())`처럼 전체 폭을 차지해야 카드가
            // 왼쪽부터 채워진다(감싸지 않으면 Column이 가운데로 정렬한다).
            SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                controller: _scrollController,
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
                            type: CardType.big,
                            imageUrl: visible[i].logoImageUrl,
                            category: visible[i].category,
                            stage: visible[i].nextStage,
                            dDay: visible[i].dDayLabel,
                            company: visible[i].companyName,
                            description: visible[i].title,
                            onCardClick: () =>
                                widget.onPopularCardClick(visible[i].id),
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
