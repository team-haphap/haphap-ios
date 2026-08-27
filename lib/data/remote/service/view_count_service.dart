import 'package:dio/dio.dart';

import '../dto/base_response.dart';

/// Android `ViewCountService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class ViewCountService {
  const ViewCountService(this._dio);

  final Dio _dio;

  Future<BaseResponse<void>> patchViewCount(int postingId) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/card-clicks',
    );
    return BaseResponse.fromJson(response.data!, null);
  }

  Future<BaseResponse<void>> patchRecordView(int postingId) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/api/v1/postings/$postingId/views',
    );
    return BaseResponse.fromJson(response.data!, null);
  }
}
