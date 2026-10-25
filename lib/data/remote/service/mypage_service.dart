import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/mypage/leave_request_dto.dart';
import '../dto/mypage/logout_request_dto.dart';
import '../dto/mypage/mypage_response_dto.dart';

/// Android `MyPageService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class MyPageService {
  const MyPageService(this._dio);

  final Dio _dio;

  Future<BaseResponse<MyPageResponseDto>> getMyPage() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/members/me');
    return BaseResponse.fromJson(response.data!, MyPageResponseDto.fromJson);
  }

  Future<void> deleteMember(LeaveRequestDto request) async {
    await _dio.delete<void>('/api/v1/members/me', data: request.toJson());
  }

  Future<void> logout(LogoutRequestDto request) async {
    await _dio.post<void>('/api/v1/auth/logout', data: request.toJson());
  }
}
