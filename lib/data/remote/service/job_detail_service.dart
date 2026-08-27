import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/detail/job_detail_dto.dart';
import '../dto/detail/job_detail_stage_dto.dart';
import '../dto/detail/job_detail_stage_statistic_dto.dart';
import '../dto/detail/job_detail_stage_status_dto.dart';

/// Android `JobDetailService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
///
/// 알림 경로는 실제 API가 `alrams`(오타)를 쓰므로 그대로 맞춘다.
class JobDetailService {
  const JobDetailService(this._dio);

  final Dio _dio;

  Future<BaseResponse<JobDetailDto>> getJobPostingDetail(int postingId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/detail',
    );
    return BaseResponse.fromJson(response.data!, JobDetailDto.fromJson);
  }

  Future<BaseResponse<JobDetailStageListDto>> getJobPostingStages(
    int postingId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/stages',
    );
    return BaseResponse.fromJson(response.data!, JobDetailStageListDto.fromJson);
  }

  Future<BaseResponse<JobDetailStageStatusListDto>> getJobPostingStageStatuses(
    int postingId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/statistics',
    );
    return BaseResponse.fromJson(
      response.data!,
      JobDetailStageStatusListDto.fromJson,
    );
  }

  Future<BaseResponse<JobDetailStageStatisticDto>> getJobPostingStageStatistic(
    int postingId,
    int stageId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/$stageId/statistics',
    );
    return BaseResponse.fromJson(
      response.data!,
      JobDetailStageStatisticDto.fromJson,
    );
  }

  Future<BaseResponse<void>> setAlarms(int postingId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/alrams',
    );
    return BaseResponse.fromJson(response.data!, null);
  }

  Future<BaseResponse<void>> deleteAlarms(int postingId) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/alrams',
    );
    return BaseResponse.fromJson(response.data!, null);
  }
}
