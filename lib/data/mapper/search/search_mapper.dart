import '../../local/model/recent_search_entity.dart';
import '../../model/joblist/job_list_item_model.dart';
import '../home/home_mapper.dart' show homeCardStage;
import '../../model/search/range_model.dart';
import '../../model/search/recent_search_item_model.dart';
import '../../model/search/related_keyword_item_model.dart';
import '../../model/search/search_auto_complete_item_model.dart';
import '../../model/search/popular_keyword_item_model.dart';
import '../../model/search/search_result_item_model.dart';
import '../../model/search/searching_model.dart';
import '../../remote/dto/search/popular_keyword_list_response_dto.dart';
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

extension PopularKeywordListResponseDtoMapper on PopularKeywordListResponseDto {
  /// 순위순, 화면설계서대로 최대 10개.
  List<PopularKeywordItemModel> toModel() {
    final sorted = [...keywords]..sort((x, y) => x.rank.compareTo(y.rank));
    return [
      for (final k in sorted.take(10))
        PopularKeywordItemModel(rank: k.rank, keyword: k.keyword),
    ];
  }
}

extension SearchResultItemDtoMapper on SearchResultItemDto {
  /// 공고 리스트와 같은 칩 규칙('발표' 없이, 다음 전형 없으면 [마감]).
  JobListItemModel toModel() {
    final chip = homeCardStage(nextStage, dDay);
    return JobListItemModel(
      id: postingId,
      imageUrl: imageUrl,
      company: companyName,
      title: title,
      category: categoryName,
      stage: chip.stage,
      dDay: chip.dDay,
    );
  }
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
    imageUrl: imageUrl ?? '',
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
    // 화면설계서: 공고 바로가기 최대 5개, 관련 검색어 최대 10개.
    relatedPostings: relatedPostings.take(5).map((e) => e.toModel()).toList(),
    relatedKeywords: relatedKeywords.take(10).map((e) => e.toModel()).toList(),
  );
}
