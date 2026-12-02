import 'package:dio/dio.dart';

import '../dto/base_response.dart';
import '../dto/passcertification/verification_summary_response_dto.dart';

/// Android `PassCertificationService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
/// 이미지 업로드는 내 상태 등록과 같은 API라 `RegisterService`를 쓴다.
class PassCertificationService {
  const PassCertificationService(this._dio);

  final Dio _dio;

  Future<BaseResponse<VerificationSummaryResponseDto>>
  getVerificationSummary() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/members/me/verifications/summary',
    );
    return BaseResponse.fromJson(
      response.data!,
      VerificationSummaryResponseDto.fromJson,
    );
  }

  Future<BaseResponse<void>> putVerificationImages(
    int registrationId,
    List<int> imageIds,
  ) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/registrations/$registrationId/verification-images',
      data: {'verificationImageIds': imageIds},
    );
    return BaseResponse.fromJson(response.data!, null);
  }
}
