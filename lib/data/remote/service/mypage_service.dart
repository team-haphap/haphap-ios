import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/account/account_response_dto.dart';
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

  Future<BaseResponse<AccountResponseDto>> getAccount() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/members/me/account',
    );
    return BaseResponse.fromJson(response.data!, AccountResponseDto.fromJson);
  }

  Future<void> deleteMember(LeaveRequestDto request) async {
    // 401은 AT 만료일 수 있어 기존 재발급/재시도 경로를 유지한다.
    // 404만 이미 존재하지 않는 회원으로 보고 완료 처리한다.
    await _dio.delete<void>(
      '/api/v1/members/me',
      data: request.toJson(),
      options: Options(
        validateStatus: (status) =>
            status != null &&
            ((status >= 200 && status < 300) || status == 404),
      ),
    );
  }

  Future<void> logout(LogoutRequestDto request) async {
    await _dio.post<void>(
      '/api/v1/auth/logout',
      data: request.toJson(),
      options: Options(
        validateStatus: (status) =>
            status != null &&
            ((status >= 200 && status < 300) || status == 401),
      ),
    );
  }
}
