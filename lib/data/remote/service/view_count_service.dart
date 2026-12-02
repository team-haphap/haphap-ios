import 'package:dio/dio.dart';

/// Android `ViewCountService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
/// 두 요청 모두 성공 시 204(본문 없음)라 응답 본문을 읽지 않는다.
class ViewCountService {
  const ViewCountService(this._dio);

  final Dio _dio;

  Future<void> patchViewCount(int postingId) async {
    await _dio.patch<void>('/api/v1/postings/$postingId/card-clicks');
  }

  Future<void> patchRecordView(int postingId) async {
    await _dio.patch<void>('/api/v1/postings/$postingId/views');
  }
}
