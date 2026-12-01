import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/search/popular_keyword_list_response_dto.dart';
import '../dto/search/search_result_list_response_dto.dart';
import '../dto/search/searching_list_response_dto.dart';

/// Android `SearchService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class SearchService {
  const SearchService(this._dio);

  final Dio _dio;

  Future<BaseResponse<PopularKeywordListResponseDto>>
  getPopularKeywordList() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/search/popular-keywords',
    );
    return BaseResponse.fromJson(
      response.data!,
      PopularKeywordListResponseDto.fromJson,
    );
  }

  /// 검색이 정상 처리된 직후 1회 호출(인기 검색어 집계, 0건이어도 집계).
  Future<void> postSearchExecution(String keyword) async {
    await _dio.post<void>(
      '/api/v1/search/executions',
      data: {'keyword': keyword},
    );
  }

  Future<BaseResponse<SearchingListResponseDto>> getAutoCompleteList(
    String? q,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/search/autocomplete',
      queryParameters: q != null ? {'q': q} : null,
    );
    return BaseResponse.fromJson(
      response.data!,
      SearchingListResponseDto.fromJson,
    );
  }

  Future<BaseResponse<SearchResultListResponseDto>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/search/postings',
      queryParameters: {
        'q': ?q,
        'category': ?category,
        'page': ?page,
        'size': ?size,
      },
    );
    return BaseResponse.fromJson(
      response.data!,
      SearchResultListResponseDto.fromJson,
    );
  }
}
