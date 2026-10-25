import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/home/home_banner_response_dto.dart';
import '../dto/home/home_my_applications_response_dto.dart';
import '../dto/home/home_popular_response_dto.dart';
import '../dto/home/home_recent_response_dto.dart';

/// Android `HomeService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class HomeService {
  const HomeService(this._dio);

  final Dio _dio;

  Future<BaseResponse<HomeBannerListDto>> getBannerList() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/banners');
    return BaseResponse.fromJson(response.data!, HomeBannerListDto.fromJson);
  }

  Future<BaseResponse<HomeRecentResponseDto>> getRecentViews() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/home/recent-views',
    );
    return BaseResponse.fromJson(
      response.data!,
      HomeRecentResponseDto.fromJson,
    );
  }

  /// [category]가 null이면 전체 카테고리를 의미한다.
  Future<BaseResponse<HomePopularResponseDto>> getPopularPostings(
    List<String>? category,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/home/popular-postings',
      queryParameters: category != null ? {'category': category} : null,
    );
    return BaseResponse.fromJson(
      response.data!,
      HomePopularResponseDto.fromJson,
    );
  }

  Future<BaseResponse<HomeMyApplicationsResponseDto>>
  getMyApplications() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/home/my-applications',
    );
    return BaseResponse.fromJson(
      response.data!,
      HomeMyApplicationsResponseDto.fromJson,
    );
  }
}
