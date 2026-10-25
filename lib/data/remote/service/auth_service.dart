import 'package:dio/dio.dart';

import '../dto/auth/apple_login_request_dto.dart';
import '../dto/auth/kakao_login_request_dto.dart';
import '../dto/auth/kakao_login_response_dto.dart';
import '../dto/auth/reissue_response_dto.dart';
import '../dto/base_response.dart';

/// Android `AuthService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class AuthService {
  const AuthService(this._dio);

  final Dio _dio;

  Future<BaseResponse<KakaoLoginResponseDto>> kakaoLogin(
    KakaoLoginRequestDto request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/kakao',
      data: request.toJson(),
    );
    return BaseResponse.fromJson(
      response.data!,
      KakaoLoginResponseDto.fromJson,
    );
  }

  /// 애플 로그인도 카카오와 같은 `AuthResponse`를 돌려준다.
  Future<BaseResponse<KakaoLoginResponseDto>> appleLogin(
    AppleLoginRequestDto request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/apple',
      data: request.toJson(),
    );
    return BaseResponse.fromJson(
      response.data!,
      KakaoLoginResponseDto.fromJson,
    );
  }

  /// [refreshToken]은 `"Bearer {token}"` 형태 그대로 헤더에 실린다.
  Future<BaseResponse<ReissueResponseDto>> postReissue(
    String refreshToken,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/reissue',
      options: Options(headers: {'Authorization': refreshToken}),
    );
    return BaseResponse.fromJson(response.data!, ReissueResponseDto.fromJson);
  }
}
