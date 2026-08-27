import '../../../dto/base_response.dart';
import '../../../dto/search/popular_list_response_dto.dart';
import '../../../dto/search/search_result_list_response_dto.dart';
import '../../../dto/search/searching_list_response_dto.dart';

abstract class SearchDataSource {
  Future<BaseResponse<PopularListResponseDto>> getPopularList();

  Future<BaseResponse<SearchingListResponseDto>> getSearchingList(String? q);

  Future<BaseResponse<SearchResultListResponseDto>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  });
}
