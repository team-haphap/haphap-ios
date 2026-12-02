import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/scrap/scrap_dto.dart';

/// Android `ScrapService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class ScrapService {
  const ScrapService(this._dio);

  final Dio _dio;

  Future<BaseResponse<List<ScrapItemResponseDto>>> getScraps() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/my-page/scraps',
    );
    return BaseResponse.fromJson(
      response.data!,
      ScrapItemResponseDto.listFromJson,
    );
  }

  Future<BaseResponse<ScrapResponseDto>> postScrap(int postingId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/scraps/$postingId',
    );
    return BaseResponse.fromJson(response.data!, ScrapResponseDto.fromJson);
  }

  Future<BaseResponse<ScrapResponseDto>> deleteScrap(int postingId) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      '/api/v1/scraps/$postingId',
    );
    return BaseResponse.fromJson(response.data!, ScrapResponseDto.fromJson);
  }
}
