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
      padding: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in searchAutoCompleteList)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AutoCompleteItem(
                    item: item,
                    onTap: () => onAutoCompleteItemClick(item.id),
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
              '관련 검색어',
              style: AppTextStyles.captionMedium12.copyWith(
                color: AppColors.gray400,
              ),
            ),
            const SizedBox(height: 8),
            for (final item in relatedKeywordList)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RelatedKeywordItem(
                  item: item,
                  onTap: () => onRelatedItemClick(item.text),
                ),
              ),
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
      child: Padding(
        padding: const EdgeInsets.only(top: 7, bottom: 7, right: 7),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.gray100, width: 1),
                ),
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
                highlightLength: item.highlightLength,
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
              highlightLength: item.highlightLength,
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
