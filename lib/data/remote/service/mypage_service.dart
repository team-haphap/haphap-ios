import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/mypage/mypage_response_dto.dart';

/// Android `MyPageService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class MyPageService {
  const MyPageService(this._dio);

  final Dio _dio;

  Future<BaseResponse<MyPageResponseDto>> getMyPage() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/members/me',
    );
    return BaseResponse.fromJson(response.data!, MyPageResponseDto.fromJson);
  }
}
