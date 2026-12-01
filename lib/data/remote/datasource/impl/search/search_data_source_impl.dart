import '../../../../remote/service/search_service.dart';
import '../../../dto/base_response.dart';
import '../../../dto/search/popular_keyword_list_response_dto.dart';
import '../../../dto/search/search_result_list_response_dto.dart';
import '../../../dto/search/searching_list_response_dto.dart';
import '../../api/search/search_data_source.dart';

class SearchDataSourceImpl implements SearchDataSource {
  const SearchDataSourceImpl(this._searchService);

  final SearchService _searchService;

  @override
  Future<BaseResponse<PopularKeywordListResponseDto>> getPopularKeywordList() {
    return _searchService.getPopularKeywordList();
  }

  @override
  Future<void> postSearchExecution(String keyword) {
    return _searchService.postSearchExecution(keyword);
  }

  @override
  Future<BaseResponse<SearchingListResponseDto>> getSearchingList(String? q) {
    return _searchService.getAutoCompleteList(q);
  }

  @override
  Future<BaseResponse<SearchResultListResponseDto>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  }) {
    return _searchService.getSearchResultList(
      q: q,
      category: category,
      page: page,
      size: size,
    );
  }
}
