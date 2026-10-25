import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/card_type.dart';
import '../../../core/widgets/card/haphap_card.dart';
import '../../../data/model/search/recent_search_item_model.dart';
import '../../../data/model/search/search_popular_item_model.dart';
import '../../../core/state/ui_state.dart';
import 'search_empty.dart';
import 'search_icon_empty.dart';

/// Android `SearchDefaultSection.kt`에 대응.
class SearchDefaultSection extends StatelessWidget {
  const SearchDefaultSection({
    super.key,
    required this.recentSearchUiState,
    required this.popularSearchUiState,
    required this.recentSearchList,
    required this.trendJobList,
    required this.onRecentItemClick,
    required this.onDeleteClick,
    required this.onCardClick,
  });

  final UiState<List<RecentSearchItemModel>> recentSearchUiState;
  final UiState<List<SearchPopularItemModel>> popularSearchUiState;
  final List<RecentSearchItemModel> recentSearchList;
  final List<SearchPopularItemModel> trendJobList;
  final ValueChanged<String> onRecentItemClick;
  final ValueChanged<int> onDeleteClick;
  final ValueChanged<int> onCardClick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '최근 검색어',
                  style: AppTextStyles.captionMedium12.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
                const SizedBox(height: 8),
                if (recentSearchUiState is UiStateSuccess)
                  if (recentSearchList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: SearchIconEmpty(text: '최근 검색어가 없습니다'),
                    )
                  else
                    for (final item in recentSearchList)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _RecentSearchItem(
                            keyword: item.keyword,
                            date: item.date,
                            onTap: () => onRecentItemClick(item.keyword),
                            onDeleteTap: () => onDeleteClick(item.id),
                          ),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.gray100,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                const SizedBox(height: 16),
                Text(
                  '인기 공고',
                  style: AppTextStyles.captionMedium12.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (popularSearchUiState is UiStateSuccess)
            if (trendJobList.isEmpty)
              const SearchEmpty(text: '인기 공고가 없습니다')
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, job) in trendJobList.indexed)
                        Padding(
                          padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                          child: SizedBox(
                            width: 186,
                            child: HapHapCard(
                              type: CardType.big,
                              imageUrl: job.imageUrl,
                              category: job.category,
                              stage: job.nextStage,
                              dDay: job.dDay,
                              company: job.companyName,
                              description: job.title,
                              onCardClick: () => onCardClick(job.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _RecentSearchItem extends StatelessWidget {
  const _RecentSearchItem({
    required this.keyword,
    required this.date,
    required this.onTap,
    required this.onDeleteTap,
  });

  final String keyword;
  final String date;
  final VoidCallback onTap;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            Expanded(
              child: Text(
                keyword,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySemiBold14.copyWith(
                  color: AppColors.gray700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              date,
              style: AppTextStyles.captionRegular12.copyWith(
                color: AppColors.gray500,
              ),
            ),
            GestureDetector(
              onTap: onDeleteTap,
              behavior: HitTestBehavior.opaque,
              child: SvgPicture.asset(
                'assets/icons/common/icn_delete.svg',
                colorFilter: const ColorFilter.mode(
                  AppColors.gray200,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
