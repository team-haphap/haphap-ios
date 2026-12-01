import '../../../../core/util/result.dart';
import '../../../model/search/recent_search_item_model.dart';
import '../../../model/search/popular_keyword_item_model.dart';
import '../../../model/search/search_result_item_model.dart';
import '../../../model/search/searching_model.dart';

abstract class SearchRepository {
  Future<Result<void>> saveRecentSearchItem(String searchText);

  /// 최근 검색순(내림차순).
  Future<Result<List<RecentSearchItemModel>>> getRecentSearchItem();

  Future<Result<void>> deleteRecentSearchItem(int id);

  /// 인기 실시간 검색어(순위순, 최대 10개).
  Future<Result<List<PopularKeywordItemModel>>> getPopularKeywordList();

  /// 검색 실행 집계.
  Future<Result<void>> postSearchExecution(String keyword);

  Future<Result<SearchingModel>> getSearchingList(String? q);

  Future<Result<SearchResultPageModel>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  });
}
