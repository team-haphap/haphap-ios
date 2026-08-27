import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/home/home_announcements_response_dto.dart';
import '../dto/home/home_banner_response_dto.dart';
import '../dto/home/home_postings_response_dto.dart';
import '../dto/home/home_today_response_dto.dart';

/// Android `HomeService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class HomeService {
  const HomeService(this._dio);

  final Dio _dio;

  Future<BaseResponse<HomeBannerListDto>> getBannerList() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/banners');
    return BaseResponse.fromJson(response.data!, HomeBannerListDto.fromJson);
  }

  Future<BaseResponse<HomeTodayResponseDto>> getCountCard() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/today',
    );
    return BaseResponse.fromJson(response.data!, HomeTodayResponseDto.fromJson);
  }

  Future<BaseResponse<HomeAnnouncementsResponseDto>> getAnnouncements() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/announcements',
    );
    return BaseResponse.fromJson(
      response.data!,
      HomeAnnouncementsResponseDto.fromJson,
    );
  }

  /// [category]가 null이면 전체 카테고리를 의미한다.
  Future<BaseResponse<HomePostingsResponseDto>> getRecentPostings(
    List<String>? category,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings',
      queryParameters: category != null ? {'category': category} : null,
    );
    return BaseResponse.fromJson(
      response.data!,
      HomePostingsResponseDto.fromJson,
    );
  }
}
