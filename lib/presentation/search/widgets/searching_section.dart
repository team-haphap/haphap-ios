import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../data/model/search/related_keyword_item_model.dart';
import '../../../data/model/search/search_auto_complete_item_model.dart';
import 'highlighted_text.dart';

/// Android `SearchingSection.kt`에 대응.
class SearchingSection extends StatelessWidget {
  const SearchingSection({
    super.key,
    required this.searchAutoCompleteList,
    required this.relatedKeywordList,
    required this.onAutoCompleteItemClick,
    required this.onRelatedItemClick,
  });

  final List<SearchAutoCompleteItemModel> searchAutoCompleteList;
  final List<RelatedKeywordItemModel> relatedKeywordList;
  final ValueChanged<int> onAutoCompleteItemClick;
  final ValueChanged<String> onRelatedItemClick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 디자인: 한 줄 44, 줄 사이 8.
            for (final (i, item) in searchAutoCompleteList.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: _AutoCompleteItem(
                  item: item,
                  onTap: () => onAutoCompleteItemClick(item.id),
                ),
              ),
            // 공고 바로가기는 일치하는 공고가 있을 때만, 관련 검색어도 있을 때만.
            if (relatedKeywordList.isNotEmpty) ...[
              if (searchAutoCompleteList.isNotEmpty) const SizedBox(height: 24),
              Text(
                '관련 검색어',
                style: AppTextStyles.captionMedium12.copyWith(
                  color: AppColors.gray400,
                ),
              ),
              const SizedBox(height: 8),
              for (final (i, item) in relatedKeywordList.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                  child: _RelatedKeywordItem(
                    item: item,
                    onTap: () => onRelatedItemClick(item.text),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AutoCompleteItem extends StatelessWidget {
  const _AutoCompleteItem({required this.item, required this.onTap});

  final SearchAutoCompleteItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      // 디자인: 위아래 4 + 높이 36(바로가기 영역) = 44. 밑줄은 높이에 더하지 않는다.
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        foregroundDecoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.gray100)),
        ),
        // 큰 글자 설정에서는 늘어난다.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  foregroundDecoration: BoxDecoration(
                    border: Border.all(color: AppColors.gray100, width: 1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  color: AppColors.white,
                  child: UrlImage(
                    url: item.imageUrl,
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: HighlightedText(
                  text: item.text,
                  highlights: item.highlights,
                  style: AppTextStyles.bodySemiBold14,
                  baseColor: AppColors.gray700,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '바로가기',
                style: AppTextStyles.captionRegular12.copyWith(
                  color: AppColors.gray600,
                ),
              ),
              const SizedBox(width: 2),
              SvgPicture.asset(
                'assets/icons/common/icn_arrow_right_20.svg',
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  AppColors.gray500,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RelatedKeywordItem extends StatelessWidget {
  const _RelatedKeywordItem({required this.item, required this.onTap});

  final RelatedKeywordItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Expanded(
            child: HighlightedText(
              text: item.text,
              highlights: item.highlights,
              style: AppTextStyles.bodySemiBold14,
              baseColor: AppColors.gray600,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          SvgPicture.asset(
            'assets/icons/common/icn_arrow_right_20.svg',
            width: 20,
            height: 20,
            colorFilter: const ColorFilter.mode(
              AppColors.gray500,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}
