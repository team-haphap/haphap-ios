import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/account/account_response_dto.dart';
import '../dto/mypage/leave_request_dto.dart';
import '../dto/mypage/logout_request_dto.dart';
import '../dto/mypage/mypage_response_dto.dart';
import '../dto/mypage/mypage_summary_response_dto.dart';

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

  Future<BaseResponse<MyPageSummaryResponseDto>> getMyPageSummary() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/my-page');
    return BaseResponse.fromJson(
      response.data!,
      MyPageSummaryResponseDto.fromJson,
    );
  }

  Future<BaseResponse<List<MyRegistrationPreviewDto>>>
  getMyRegistrationsPreview() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/my-page/registrations/preview',
    );
    return BaseResponse.fromJson(
      response.data!,
      MyRegistrationPreviewDto.listFromJson,
    );
  }

  Future<BaseResponse<MyApplicationResponseDto>> getMyApplicationList(
    String filter,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/my-page/registrations',
      queryParameters: {'filter': filter},
    );
    return BaseResponse.fromJson(
      response.data!,
      MyApplicationResponseDto.fromJson,
    );
  }

  /// 사용 가능하면 200, 중복이면 409, 형식 오류면 400(DioException)으로 온다.
  Future<void> getNicknameValidation(String nickname) async {
    await _dio.get<Map<String, dynamic>>(
      '/api/v1/members/me/nickname/validation',
      queryParameters: {'nickname': nickname},
    );
  }

  /// 닉네임은 쿼리, 이미지는 multipart `profileImage`로 보낸다(서버 문서 기준).
  Future<BaseResponse<MemberProfileResponseDto>> patchProfile({
    String? nickname,
    String? imagePath,
    String? imageFileName,
  }) async {
    final form = FormData();
    if (imagePath != null) {
      final name = imageFileName ?? imagePath.split('/').last;
      final ext = name.contains('.')
          ? name.substring(name.lastIndexOf('.') + 1).toLowerCase()
          : '';
      final subtype = switch (ext) {
        'png' => 'png',
        'webp' => 'webp',
        'heic' || 'heif' => ext,
        _ => 'jpeg',
      };
      form.files.add(
        MapEntry(
          'profileImage',
          await MultipartFile.fromFile(
            imagePath,
            filename: name,
            contentType: DioMediaType('image', subtype),
          ),
        ),
      );
    }
    final response = await _dio.patch<Map<String, dynamic>>(
      '/api/v1/members/me',
      queryParameters: {'nickname': ?nickname},
      data: form,
    );
    return BaseResponse.fromJson(
      response.data!,
      MemberProfileResponseDto.fromJson,
    );
  }
}
