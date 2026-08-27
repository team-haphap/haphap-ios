import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/joblist/job_list_response_dto.dart';

/// Android `JobListService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class JobListService {
  const JobListService(this._dio);

  final Dio _dio;

  /// [category]가 null이면 전체 카테고리를 의미한다.
  Future<BaseResponse<JobListResponseDto>> getJobList(
    List<String>? category,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/all',
      queryParameters: category != null ? {'category': category} : null,
    );
    return BaseResponse.fromJson(response.data!, JobListResponseDto.fromJson);
  }
}
