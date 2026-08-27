import '../../../../core/util/result.dart';
import '../../../model/search/recent_search_item_model.dart';
import '../../../model/search/search_popular_item_model.dart';
import '../../../model/search/search_result_item_model.dart';
import '../../../model/search/searching_model.dart';

abstract class SearchRepository {
  Future<Result<void>> saveRecentSearchItem(String searchText);

  /// 최근 검색순(내림차순).
  Future<Result<List<RecentSearchItemModel>>> getRecentSearchItem();

  Future<Result<void>> deleteRecentSearchItem(int id);

  Future<Result<List<SearchPopularItemModel>>> getPopularList();

  Future<Result<SearchingModel>> getSearchingList(String? q);

  Future<Result<SearchResultPageModel>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  });
}
