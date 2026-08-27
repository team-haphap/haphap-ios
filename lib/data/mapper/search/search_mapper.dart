import '../../../domain/entity/home/job_category.dart';
import '../../local/model/recent_search_entity.dart';
import '../../model/search/range_model.dart';
import '../../model/search/recent_search_item_model.dart';
import '../../model/search/related_keyword_item_model.dart';
import '../../model/search/search_auto_complete_item_model.dart';
import '../../model/search/search_popular_item_model.dart';
import '../../model/search/search_result_item_model.dart';
import '../../model/search/searching_model.dart';
import '../../remote/dto/search/popular_list_response_dto.dart';
import '../../remote/dto/search/search_result_list_response_dto.dart';
import '../../remote/dto/search/searching_list_response_dto.dart';

/// Android `SearchMapper.kt`에 대응.
extension RecentSearchEntityMapper on RecentSearchEntity {
  RecentSearchItemModel toModel() {
    final date = DateTime.fromMillisecondsSinceEpoch(searchedAt);
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return RecentSearchItemModel(id: id, keyword: searchText, date: '$mm.$dd');
  }
}

extension PopularItemDtoMapper on PopularItemDto {
  SearchPopularItemModel toModel() => SearchPopularItemModel(
    id: id,
    imageUrl: imageUrl,
    category: JobCategory.fromLabel(category),
    nextStage: nextStage,
    dDay: daysUntilNextStage,
    title: title,
    companyName: companyName,
  );
}

extension PopularListResponseDtoMapper on PopularListResponseDto {
  List<SearchPopularItemModel> toModel() =>
      postings.map((e) => e.toModel()).toList();
}

extension SearchResultItemDtoMapper on SearchResultItemDto {
  SearchResultItemModel toModel() => SearchResultItemModel(
    id: postingId,
    imageUrl: imageUrl,
    companyName: companyName,
    category: JobCategory.fromLabel(categoryName),
    stage: nextStage ?? '',
    dDay: dDay,
    title: title,
  );
}

extension SearchResultListResponseDtoMapper on SearchResultListResponseDto {
  SearchResultPageModel toModel() => SearchResultPageModel(
    results: postings.map((e) => e.toModel()).toList(),
    page: page,
    size: size,
    hasNext: hasNext,
  );
}

extension HighlightRangeDtoMapper on HighlightRangeDto {
  RangeModel toModel() => RangeModel(start: start, end: end);
}

extension AutoCompleteShortcutDtoMapper on AutoCompleteShortcutDto {
  SearchAutoCompleteItemModel toModel() => SearchAutoCompleteItemModel(
    id: postingId,
    imageUrl: imageUrl,
    text: name,
    highlightLength: highlightRanges.isEmpty
        ? const RangeModel(start: 0, end: 0)
        : highlightRanges.first.toModel(),
  );
}

extension RelatedKeywordDtoMapper on RelatedKeywordDto {
  RelatedKeywordItemModel toModel() => RelatedKeywordItemModel(
    id: keywordId,
    text: name,
    highlightLength: highlightRanges.isEmpty
        ? const RangeModel(start: 0, end: 0)
        : highlightRanges.first.toModel(),
  );
}

extension SearchingListResponseDtoMapper on SearchingListResponseDto {
  SearchingModel toModel() => SearchingModel(
    relatedPostings: relatedPostings.map((e) => e.toModel()).toList(),
    relatedKeywords: relatedKeywords.map((e) => e.toModel()).toList(),
  );
}
