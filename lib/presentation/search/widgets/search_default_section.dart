import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/state/ui_state.dart';
import '../../../data/model/search/popular_keyword_item_model.dart';
import '../../../data/model/search/recent_search_item_model.dart';
import 'search_icon_empty.dart';

/// 검색 첫 화면 — [최근 검색어] + [인기 실시간 검색어]
/// (디자인 '검색 창 클릭했을 때', Android `SearchDefaultSection.kt`).
class SearchDefaultSection extends StatelessWidget {
  const SearchDefaultSection({
    super.key,
    required this.recentSearchUiState,
    required this.recentSearchList,
    required this.popularKeywordList,
    required this.showPopular,
    required this.onRecentItemClick,
    required this.onDeleteClick,
    required this.onPopularItemClick,
  });

  final UiState<List<RecentSearchItemModel>> recentSearchUiState;
  final List<RecentSearchItemModel> recentSearchList;
  final List<PopularKeywordItemModel> popularKeywordList;

  /// 검색어 입력 중에는 인기 검색어를 숨긴다(디자인 'db에 없는 단어 검색 시').
  final bool showPopular;
  final ValueChanged<String> onRecentItemClick;
  final ValueChanged<int> onDeleteClick;
  final ValueChanged<String> onPopularItemClick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle('최근 검색어'),
                if (recentSearchUiState is UiStateSuccess)
                  if (recentSearchList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: SearchIconEmpty(text: '최근 검색어가 없습니다'),
                    )
                  else
                    for (final item in recentSearchList) ...[
                      const SizedBox(height: 8),
                      _RecentSearchItem(
                        keyword: item.keyword,
                        date: item.date,
                        onTap: () => onRecentItemClick(item.keyword),
                        onDeleteTap: () => onDeleteClick(item.id),
                      ),
                    ],
              ],
            ),
          ),
          if (showPopular)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('인기 실시간 검색어'),
                  if (popularKeywordList.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final item in popularKeywordList)
                      _PopularKeywordItem(
                        item: item,
                        onTap: () => onPopularItemClick(item.keyword),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.captionMedium12.copyWith(color: AppColors.gray400),
    );
  }
}

/// 최근 검색어 한 줄 — 검색어(1줄 말줄임) · 날짜(MM.DD) · X.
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 2),
        // 선은 높이에 더하지 않는다(디자인 한 줄 40 = 위아래 2 + 36).
        foregroundDecoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.gray100)),
        ),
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
                width: 36,
                height: 36,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 인기 실시간 검색어 한 줄 — 1~3위 파란 순위, 4위부터 회색.
class _PopularKeywordItem extends StatelessWidget {
  const _PopularKeywordItem({required this.item, required this.onTap});

  final PopularKeywordItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isTop = item.rank <= 3;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 16),
              child: Text(
                '${item.rank}',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySemiBold14.copyWith(
                  color: isTop ? AppColors.primary500 : AppColors.gray400,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.keyword,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (isTop
                            ? AppTextStyles.bodySemiBold14
                            : AppTextStyles.bodyMedium14)
                        .copyWith(
                          color: isTop ? AppColors.gray700 : AppColors.gray600,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
